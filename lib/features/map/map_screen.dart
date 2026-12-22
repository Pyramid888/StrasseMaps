import 'dart:ui' show FontFeature;
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:strasse/core/i18n/tr_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:strasse/app/theme/app_theme.dart';
import 'package:strasse/app/widgets/common.dart';
import 'package:strasse/app/widgets/nav_helpers.dart';
import 'package:strasse/core/core.dart';
import 'package:strasse/data/providers/providers.dart';
import 'package:strasse/domain/domain.dart';
import 'package:strasse/features/location/location_prompt.dart';
import 'package:strasse/features/location/location_service.dart';
import 'package:strasse/features/map/strasse_map.dart';
import 'package:strasse/features/map/poi_badges.dart';
import 'package:strasse/features/places/place_sheet.dart';
import 'package:strasse/features/places/poi_sheet.dart';
import 'package:strasse/features/routing/route_preview_page.dart';
import 'package:strasse/features/search/search_page.dart';
import 'package:strasse/features/settings/settings_model.dart';
import 'package:strasse/features/traffic/report_sheet.dart';
import 'package:strasse/features/traffic/traffic_controller.dart';
import 'package:strasse/features/transit/transit_sheets.dart';
import 'package:strasse/features/transit/transit_style.dart';
import 'package:strasse/features/widgets/navigation_widget_sync.dart';
import 'package:url_launcher/url_launcher.dart';

enum FollowMode { off, follow, heading }

/// Onglet Carte : carte plein écran, recherche, couches, position, signalements et fiche de lieu.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  StrasseMapController? _map;
  FollowMode _follow = FollowMode.off;
  Place? _selected;
  GeoPoint? _streetViewTarget;
  bool _selectedLoading = false;
  CancelToken? _reverseCancel;
  String? _resultsLabel;
  Timer? _idleDebounce;
  Timer? _widgetSnapshotDebounce;
  DateTime _lastWidgetSnapshot = DateTime.fromMillisecondsSinceEpoch(0);
  bool _widgetSnapshotBusy = false;
  bool _widgetLocationLookupBusy = false;
  bool _widgetNearbyLookupBusy = false;
  CancelToken? _widgetNearbyCancel;
  int _lastHandledWidgetSearchRequest = 0;
  DateTime _lastWidgetLocationLookup = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastWidgetNearbyLookup = DateTime.fromMillisecondsSinceEpoch(0);
  GeoPoint? _lastWidgetLocationPoint;
  GeoPoint? _lastWidgetNearbyPoint;
  double _bearing = 0;
  CancelToken? _transitCancel;
  bool _transitErrorShown = false;
  CancelToken? _poiCancel;
  bool _poiErrorShown = false;

  @override
  void dispose() {
    _idleDebounce?.cancel();
    _widgetSnapshotDebounce?.cancel();
    _reverseCancel?.cancel();
    _transitCancel?.cancel();
    _poiCancel?.cancel();
    _widgetNearbyCancel?.cancel();
    super.dispose();
  }

  void _onReady(StrasseMapController c) {
    _map = c;
    c.trackUserGestures = true;
    c.onUserMoved = () {
      c.clearFollowCamera();
      if (_follow != FollowMode.off && mounted) setState(() => _follow = FollowMode.off);
    };
    c.onEventTapped = (e) {
      showModalBottomSheet<void>(context: context, builder: (_) => EventSheet(event: e));
    };
    c.onLineTag = (tag) {
      if (tag is TransitLine) showModalBottomSheet<void>(context: context, builder: (_) => LineSheet(line: tag));
    };
    _pushUser(ref.read(locationControllerProvider));
    _pushEvents(ref.read(trafficProvider));
    _pushResults(ref.read(mapResultsProvider));
    final s = ref.read(settingsProvider);
    c.setUser(ref.read(locationControllerProvider).fix?.point, color: s.primary);
    _idle();
  }

  void _pushUser(LocationState st) {
    final c = _map;
    if (c == null) return;
    final fix = st.fix;
    final primary = ref.read(settingsProvider).primary;
    if (fix == null) {
      c.setUser(null);
      return;
    }
    _resolveWidgetLocationLabel(fix.point);
    _resolveWidgetNearbyPlaces(fix.point);
    final stale = DateTime.now().difference(fix.time).inSeconds > 20;
    c.setVehicle(ref.read(settingsProvider).vehicleIcon);
    c.setUser(fix.point, accuracy: fix.accuracyM, stale: stale, color: primary, bearing: fix.hasHeading ? fix.headingDeg : null);
    if (_follow != FollowMode.off) {
      // Caméra pilotée image par image, comme le véhicule : pas de saccade à chaque mesure GPS.
      c.setFollowCamera(zoom: _follow == FollowMode.heading ? 16.5 : 16, useHeading: _follow == FollowMode.heading && fix.hasHeading, fallbackBearing: 0);
    } else {
      c.clearFollowCamera();
    }
  }

  void _resolveWidgetLocationLabel(GeoPoint point) {
    final now = DateTime.now();
    final previous = _lastWidgetLocationPoint;
    if (_widgetLocationLookupBusy ||
        now.difference(_lastWidgetLocationLookup) < const Duration(minutes: 5) &&
            previous != null &&
            distanceM(previous, point) < 200) {
      return;
    }

    _widgetLocationLookupBusy = true;
    _lastWidgetLocationLookup = now;
    _lastWidgetLocationPoint = point;
    unawaited(() async {
      try {
        final place = await ref.read(geocoderProvider).reverse(point);
        if (!mounted) return;
        final addressParts = (place?.address ?? '')
            .split(',')
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .toList(growable: false);
        final street = addressParts.isNotEmpty
            ? addressParts.first
            : (place?.name.trim() ?? '');
        final city = addressParts.length > 1 ? addressParts[1].toUpperCase() : '';
        await NavigationWidgetSync.updateLocationLabel(
          street.isEmpty ? 'Ma position' : street,
          city: city,
        );
      } catch (_) {
        await NavigationWidgetSync.updateLocationLabel('Ma position', city: '');
      } finally {
        _widgetLocationLookupBusy = false;
      }
    }());
  }

  void _resolveWidgetNearbyPlaces(GeoPoint point) {
    final now = DateTime.now();
    final previous = _lastWidgetNearbyPoint;
    if (_widgetNearbyLookupBusy ||
        now.difference(_lastWidgetNearbyLookup) < const Duration(minutes: 5) &&
            previous != null &&
            distanceM(previous, point) < 200) {
      return;
    }

    final service = ref.read(poiServiceProvider);
    if (!service.configured) return;

    _widgetNearbyLookupBusy = true;
    _lastWidgetNearbyLookup = now;
    _lastWidgetNearbyPoint = point;
    final token = _widgetNearbyCancel = CancelToken();

    unawaited(() async {
      try {
        final places = await service.nearby(
          point,
          radiusM: 900,
          limit: 8,
          cancel: token,
        );
        if (!mounted || token.isCancelled) return;
        await NavigationWidgetSync.updateNearbyPlaces(places);
      } catch (error) {
        if (error is DioException && CancelToken.isCancel(error)) return;
        // A temporary public Overpass failure keeps the last successful widget summary.
      } finally {
        if (identical(_widgetNearbyCancel, token)) {
          _widgetNearbyCancel = null;
          _widgetNearbyLookupBusy = false;
        }
      }
    }());
  }

  /// Couche « Transports en commun » : lignes et arrêts publiés pour la zone visible.
  Future<void> _loadTransit() async {
    final c = _map;
    if (c == null) return;
    _transitCancel?.cancel();
    if (!ref.read(settingsProvider).showTransit) {
      c.setExtraLines(const []);
      c.setTransitStops(const []);
      return;
    }
    final b = ref.read(mapViewportProvider);
    if (b == null) return;
    final token = _transitCancel = CancelToken();
    final res = await TransitOverlay.load(ref.read(transitDataProvider), b, cancel: token);
    if (!mounted || token.isCancelled) return;
    if (res.zoomHint) {
      c.setExtraLines(const []);
      c.setTransitStops(const []);
      return;
    }
    c.setExtraLines(TransitOverlay.polylines(res.lines));
    c.setTransitStops(TransitOverlay.pins(res.stops, (s) => showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => StopSheet(stop: s))));
    if (res.error != null && !_transitErrorShown) {
      final failure = toFailure(res.error!);
      // Un endpoint de données auxiliaire inaccessible ne doit pas afficher un faux avertissement
      // global alors que le fond de carte et le GPS fonctionnent normalement.
      if (failure.code != 'connection_error') {
        _transitErrorShown = true;
        showMessage(context, failure.message);
      }
    }
  }

  /// Couches « Hôtels », « Restaurants » et « Sites » : établissements de la zone visible (zone assez petite).
  Future<void> _loadPois() async {
    final c = _map;
    if (c == null) return;
    _poiCancel?.cancel();
    final s = ref.read(settingsProvider);
    final b = ref.read(mapViewportProvider);
    if (b == null || !(s.showHotels || s.showRestaurants || s.showTourismSites)) {
      c.setPoiPins(const []);
      return;
    }
    final token = _poiCancel = CancelToken();
    final svc = ref.read(poiServiceProvider);
    final from = ref.read(locationControllerProvider).fix?.point ?? b.center;
    final all = <Poi>[];
    Object? error;
    for (final (on, load, color) in [
      (s.showHotels, () => svc.hotels(b, from: from, cancel: token), const Color(0xFF6A1B9A)),
      (s.showRestaurants, () => svc.restaurants(b, from: from, cancel: token), const Color(0xFFE65100)),
      (s.showTourismSites, () => svc.tourism(b, from: from, cancel: token), const Color(0xFF00796B)),
    ]) {
      if (!on) continue;
      try {
        for (final p in await load()) {
          all.add(p);
          _poiColors[p.id] = color;
        }
      } catch (e) {
        if (e is DioException && CancelToken.isCancel(e)) return;
        error = e;
      }
    }
    if (!mounted || token.isCancelled) return;
    c.setPoiPins([
      for (final p in all.take(150))
        MapPin(
          id: 'poi:${p.id}',
          point: p.point,
          color: _poiColors[p.id] ?? Colors.teal,
          radius: 7,
          iconImage: PoiBadges.forPoi(p.kind.name, p.place.category).image,
          onTap: () => _openPoi(p),
        ),
    ]);
    if (error != null && all.isEmpty && !_poiErrorShown) {
      final f = toFailure(error);
      // Un niveau de zoom insuffisant est un état normal de la carte, pas une erreur à notifier en boucle.
      if (f.code != 'zoom_in' && f.code != 'connection_error') {
        _poiErrorShown = true;
        showMessage(context, f.message);
      }
    }
  }

  final Map<String, Color> _poiColors = {};

  Future<Place> _resolveUnnamedAddress(Place place, {CancelToken? cancel}) async {
    if (place.name.trim().isNotEmpty) return place;
    try {
      final resolved = await ref.read(geocoderProvider).reverse(place.point, cancel: cancel);
      if (resolved == null) return place;
      return Place(
        id: place.id,
        name: resolved.name,
        point: place.point,
        address: resolved.address?.trim().isNotEmpty == true ? resolved.address : place.address,
        category: place.category ?? resolved.category,
        phone: place.phone ?? resolved.phone,
        website: place.website ?? resolved.website,
        openingHours: place.openingHours ?? resolved.openingHours,
        description: place.description ?? resolved.description,
        source: place.source,
      );
    } catch (_) {
      return place;
    }
  }

  Future<void> _openPoi(Poi p) async {
    final token = CancelToken();
    final place = await _resolveUnnamedAddress(p.place, cancel: token);
    if (!mounted || token.isCancelled) return;
    final resolvedPoi = Poi(
      place: place,
      kind: p.kind,
      source: p.source,
      photoUrl: p.photoUrl,
      stars: p.stars,
      popularity: p.popularity,
      cuisine: p.cuisine,
      reservationUrl: p.reservationUrl,
      email: p.email,
      distanceMeters: p.distanceMeters,
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => PoiSheet(
        poi: resolvedPoi,
        onRoute: () {
          Navigator.of(ctx).pop();
          _route(place);
        },
      ),
    );
  }

  void _pushEvents(TrafficState t) {
    final show = ref.read(settingsProvider).showTrafficEvents;
    _map?.setEvents(show ? t.events : const []);
  }

  void _pushResults(List<Place> results) {
    final c = _map;
    if (c == null) return;
    c.setPins([
      for (final p in results)
        MapPin(
          id: p.id,
          point: _selected?.id == p.id ? (_streetViewTarget ?? p.point) : p.point,
          color: Color(ref.read(settingsProvider).markerColor),
          onTap: () => _select(p),
        ),
      if (_selected != null && !results.any((r) => r.id == _selected!.id))
        MapPin(
          id: 'selected',
          point: _streetViewTarget ?? _selected!.point,
          color: Color(ref.read(settingsProvider).markerColor),
          radius: 10,
          iconImage: 'strasse-selected-pin',
        ),
    ]);
  }

  Future<void> _select(Place p, {bool loading = false, bool fly = true}) async {
    _reverseCancel?.cancel();
    final token = _reverseCancel = CancelToken();
    setState(() {
      _selected = p;
      _streetViewTarget = p.point;
      _selectedLoading = loading || p.name.trim().isEmpty;
    });
    _pushResults(ref.read(mapResultsProvider));
    if (p.name.trim().isEmpty) {
      final resolved = await _resolveUnnamedAddress(p, cancel: token);
      if (!mounted || token.isCancelled) return;
      setState(() {
        _selected = resolved;
        _selectedLoading = false;
      });
    }
    if (fly) {
      final size = MediaQuery.sizeOf(context);
      await _map?.flyToWithOffset(
        p.point,
        zoom: 16,
        verticalOffset: size.height * (size.width >= 560 ? 0.07 : 0.13),
      );
    }
  }

  void _clearSelection() {
    _reverseCancel?.cancel();
    setState(() {
      _selected = null;
      _streetViewTarget = null;
      _selectedLoading = false;
      _resultsLabel = null;
    });
    ref.read(mapResultsProvider.notifier).state = const [];
    _pushResults(const []);
  }

  Future<void> _longPress(GeoPoint p) async {
    await _select(Place.fromCoordinates(p), loading: true, fly: false);
  }

  Future<void> _openSearch() async {
    final out = await Navigator.of(context).push<SearchOutcome>(MaterialPageRoute(builder: (_) => const SearchPage()));
    if (out == null || !mounted) return;
    if (out.place != null) {
      ref.read(mapResultsProvider.notifier).state = const [];
      setState(() => _resultsLabel = null);
      await _select(out.place!);
    } else if (out.results.isNotEmpty) {
      ref.read(mapResultsProvider.notifier).state = out.results;
      setState(() {
        _resultsLabel = out.label;
        _selected = null;
        _streetViewTarget = null;
      });
      await _map?.fitPoints([for (final r in out.results) r.point], top: 140, bottom: 220);
    }
  }

  Future<void> _locate() async {
    final ok = await ensureLocation(context, ref);
    if (!ok || !mounted) return;
    final fix = ref.read(locationControllerProvider).fix ?? await ref.read(locationControllerProvider.notifier).currentFix();
    if (fix == null) {
      if (mounted) showMessage(context, 'Position introuvable pour le moment. Vérifiez le signal GPS puis réessayez.');
      return;
    }
    final next = switch (_follow) {
      FollowMode.off => FollowMode.follow,
      FollowMode.follow => FollowMode.heading,
      FollowMode.heading => FollowMode.follow,
    };
    setState(() => _follow = next);
    await _map?.flyTo(fix.point, zoom: next == FollowMode.heading ? 16.5 : 15.5, bearing: (next == FollowMode.heading && fix.hasHeading) ? fix.headingDeg : 0);
  }

  void _idle() {
    _idleDebounce?.cancel();
    _idleDebounce = Timer(const Duration(milliseconds: 500), () async {
      final c = _map;
      if (c == null || !mounted) return;
      final b = await c.visibleBounds();
      if (b == null || !mounted) return;
      ref.read(mapViewportProvider.notifier).state = b;
      final center = c.center;
      final targetMoved = _selected != null && center != null &&
          (_streetViewTarget == null || distanceM(_streetViewTarget!, center) >= 3);
      if (targetMoved) {
        _streetViewTarget = center;
        _pushResults(ref.read(mapResultsProvider));
      }
      setState(() => _bearing = c.bearing);
      if (ref.read(settingsProvider).showTrafficEvents) ref.read(trafficProvider.notifier).refresh(b);
      _loadTransit();
      _loadPois();
      _scheduleWidgetMapPreview();
    });
  }

  /// Met à jour l'image native du widget après un déplacement de carte, avec temporisation
  /// pour éviter des captures et des écritures dans le groupe partagé à chaque frame.
  void _scheduleWidgetMapPreview() {
    _widgetSnapshotDebounce?.cancel();
    _widgetSnapshotDebounce = Timer(const Duration(seconds: 3), () async {
      if (!mounted || _widgetSnapshotBusy || DateTime.now().difference(_lastWidgetSnapshot) < const Duration(seconds: 30)) return;
      final map = _map;
      if (map == null || !map.isReady) return;
      _widgetSnapshotBusy = true;
      try {
        final png = await map.takeWidgetSnapshot();
        if (!mounted || png == null || png.isEmpty) return;
        final config = ref.read(providerResolverProvider).config;
        final attribution = [
          AppConfig.osmAttribution,
          if (config.tilesAttribution.trim().isNotEmpty) config.tilesAttribution.trim(),
        ].join(' · ');
        await NavigationWidgetSync.updateMapPreview(png, attribution: attribution);
        _lastWidgetSnapshot = DateTime.now();
      } finally {
        _widgetSnapshotBusy = false;
      }
    });
  }

  void _route(Place p) {
    pushPage(context, RoutePreviewPage(destination: p), reduce: ref.read(settingsProvider).reduceAnimations);
  }

  @override
  Widget build(BuildContext context) {
    // Demandes venues d'autres onglets (accueil, favoris, trajets).
    ref.listen<MapFocus?>(mapFocusProvider, (_, f) {
      if (f == null) return;
      ref.read(mapFocusProvider.notifier).state = null;
      _select(f.place);
    });
    ref.listen<LocationState>(locationControllerProvider, (_, n) => _pushUser(n));
    ref.listen<TrafficState>(trafficProvider, (_, n) => _pushEvents(n));
    ref.listen<List<Place>>(mapResultsProvider, (_, n) => _pushResults(n));
    final widgetSearchRequest = ref.watch(homeWidgetSearchRequestProvider);
    if (widgetSearchRequest > _lastHandledWidgetSearchRequest) {
      _lastHandledWidgetSearchRequest = widgetSearchRequest;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openSearch();
      });
    }
    ref.listen<AppSettings>(settingsProvider, (a, b) {
      if (a?.showTrafficEvents != b.showTrafficEvents) _pushEvents(ref.read(trafficProvider));
      if (a?.showTransit != b.showTransit) _loadTransit();
      if (a?.showHotels != b.showHotels || a?.showRestaurants != b.showRestaurants || a?.showTourismSites != b.showTourismSites) {
        _poiErrorShown = false;
        _loadPois();
      }
      if (a?.primaryColor != b.primaryColor) _pushUser(ref.read(locationControllerProvider));
    });

    final cs = context.cs;
    final loc = ref.watch(locationControllerProvider);
    final traffic = ref.watch(trafficProvider);
    final online = ref.watch(onlineProvider).valueOrNull ?? true;
    final padding = MediaQuery.paddingOf(context);
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape && MediaQuery.sizeOf(context).width >= 560;
    // En paysage, la barre d'onglets est verticale : plus de bande réservée en bas.
    final navBarSpace = isLandscape ? 4 + padding.bottom : 8;
    final sheetOpen = _selected != null;

    return Stack(
      children: [
        Positioned.fill(
          child: StrasseMap(
            onReady: _onReady,
            onTap: (_) {
              if (_selected != null) _clearSelection();
            },
            onLongPress: _longPress,
            onPlaceTap: (p) => _select(p),
            onCameraIdle: _idle,
            attributionBottomPadding: sheetOpen ? 12 : navBarSpace - 4,
          ),
        ),
        // Barre de recherche + couches.
        Positioned(
          left: 16,
          right: 16,
          top: padding.top + 10,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: context.sc.panel,
                      elevation: 4,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: _openSearch,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded, color: cs.onSurfaceVariant),
                              const SizedBox(width: 10),
                              Expanded(child: Text(_resultsLabel ?? 'Rechercher un lieu ou une adresse', style: TextStyle(color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis)),
                              if (_resultsLabel != null) GestureDetector(onTap: _clearSelection, child: Icon(Icons.close_rounded, color: cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _RoundButton(
                    icon: Icons.layers_rounded,
                    tooltip: tr('Couches de la carte'),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => DraggableScrollableSheet(
                        expand: false,
                        initialChildSize: 0.6,
                        minChildSize: 0.35,
                        maxChildSize: 0.9,
                        builder: (context, scrollController) => _LayersSheet(scrollController: scrollController),
                      ),
                    ),
                  ),
                ],
              ),
              if (!online)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: InfoBanner(icon: Icons.wifi_off_rounded, tone: BannerTone.warning, compact: true, message: 'Hors connexion : seules les zones téléchargées s\'affichent.'),
                ),
              if (traffic.message != null && online)
                Padding(padding: const EdgeInsets.only(top: 8), child: InfoBanner(icon: Icons.info_outline_rounded, compact: true, message: traffic.message!)),
              if (loc.status == LocationStatus.serviceOff || loc.status == LocationStatus.denied || loc.status == LocationStatus.deniedForever)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: InfoBanner(
                    icon: Icons.location_off_rounded,
                    compact: true,
                    tone: BannerTone.warning,
                    message: 'Position indisponible.',
                    action: 'Activer',
                    onAction: _locate,
                  ),
                ),
            ],
          ),
        ),
        // Vitesse actuelle (GPS), affichée en permanence : valeur si la position est récente et assez précise, « — » sinon,
        // et un état explicite si la localisation est refusée ou désactivée.
        if (!(isLandscape && sheetOpen))
          Positioned(
            left: 16,
            bottom: (sheetOpen && !isLandscape ? 330 : navBarSpace + 8),
            child: _LiveSpeedChip(
              speedMps: (loc.fix != null && DateTime.now().difference(loc.fix!.time).inSeconds <= 15 && loc.fix!.quality != FixQuality.poor) ? loc.fix!.speedMps : null,
              unavailable: loc.status == LocationStatus.denied || loc.status == LocationStatus.deniedForever || loc.status == LocationStatus.serviceOff,
              units: ref.watch(settingsProvider).units,
            ),
          ),
        // Boutons à droite.
        Positioned(
          right: 16,
          bottom: (sheetOpen && !isLandscape ? 330 : navBarSpace + 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_bearing.abs() > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RoundButton(
                    tooltip: tr('Orienter la carte vers le nord'),
                    onTap: () => _map?.resetNorth(),
                    child: Transform.rotate(angle: -_bearing * 3.14159265 / 180, child: Icon(Icons.navigation_rounded, color: context.sc.danger)),
                  ),
                ),
              // En paysage la hauteur manque : le zoom se fait au pincement (les boutons +/− reviennent en portrait).
              if (!isLandscape) ...[
                _RoundButton(icon: Icons.add_rounded, tooltip: tr('Zoom avant'), onTap: () => _map?.zoomBy(1)),
                const SizedBox(height: 10),
                _RoundButton(icon: Icons.remove_rounded, tooltip: tr('Zoom arrière'), onTap: () => _map?.zoomBy(-1)),
                const SizedBox(height: 10),
              ],
              _RoundButton(
                tooltip: tr(switch (_follow) {
                  FollowMode.off => 'Me localiser',
                  FollowMode.follow => 'Suivre avec la direction',
                  FollowMode.heading => 'Suivi avec la direction actif',
                }),
                onTap: _locate,
                highlighted: _follow != FollowMode.off,
                child: Icon(
                  _follow == FollowMode.heading ? Icons.navigation_rounded : (_follow == FollowMode.follow ? Icons.my_location_rounded : Icons.location_searching_rounded),
                  color: _follow != FollowMode.off ? cs.onPrimary : cs.primary,
                ),
              ),
              if (!sheetOpen) ...[
                const SizedBox(height: 10),
                FloatingActionButton.small(
                  heroTag: 'report',
                  tooltip: tr('Signaler un événement'),
                  backgroundColor: cs.errorContainer,
                  foregroundColor: cs.onErrorContainer,
                  onPressed: () async {
                    final here = ref.read(locationControllerProvider).fix?.point;
                    final point = here ?? _map?.center;
                    if (point == null) {
                      showMessage(context, 'Position introuvable : activez la localisation pour signaler un événement.');
                      return;
                    }
                    await showReportSheet(context, ref, point);
                  },
                  child: const Icon(Icons.campaign_rounded),
                ),
              ],
            ],
          ),
        ),
        if (_selected != null)
          Positioned(
            top: 0,
            left: 12,
            right: isLandscape ? MediaQuery.sizeOf(context).width * 0.45 : 12,
            bottom: 0,
            child: DraggableScrollableSheet(
              initialChildSize: 0.38,
              minChildSize: 0.34,
              maxChildSize: 0.9,
              snap: true,
              snapSizes: const [0.38, 0.9],
              builder: (sheetContext, scrollController) => Material(
                color: context.sc.panel,
                elevation: 10,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 2),
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.cs.onSurfaceVariant.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: PlaceSheet(
                            place: _selected!,
                            loading: _selectedLoading,
                            distanceFrom: loc.fix?.point,
                            streetViewPoint: _streetViewTarget ?? _selected!.point,
                            onClose: _clearSelection,
                            onRoute: () => _route(_selected!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({this.icon, this.child, required this.onTap, required this.tooltip, this.highlighted = false});
  final IconData? icon;
  final Widget? child;
  final VoidCallback onTap;
  final String tooltip;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Tooltip(
      message: tr(tooltip),
      child: Material(
        color: highlighted ? cs.primary : context.sc.panel,
        elevation: 4,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 48, height: 48, child: Center(child: child ?? Icon(icon, color: cs.onSurface))),
        ),
      ),
    );
  }
}

/// Couches et style de carte.
enum _MapTypeMode { standard, satellite, relief }

class _LayersSheet extends ConsumerWidget {
  const _LayersSheet({this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final mapSource = ref.watch(providerResolverProvider).mapSource();
    final mapSourceAvailable = mapSource.available;
    final config = ref.watch(appConfigProvider);
    final selectedMode = s.showSatellite
        ? _MapTypeMode.satellite
        : (s.showRelief ? _MapTypeMode.relief : _MapTypeMode.standard);

    void selectMode(_MapTypeMode mode) {
      ctrl.update((x) => x.copyWith(
            showSatellite: mode == _MapTypeMode.satellite,
            showRelief: mode == _MapTypeMode.relief,
          ));
    }

    return SafeArea(
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Type de carte'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MapTypeTile(
                  title: 'Carte',
                  icon: Icons.map_outlined,
                  mode: _MapTypeMode.standard,
                  selected: selectedMode == _MapTypeMode.standard,
                  onTap: () => selectMode(_MapTypeMode.standard),
                ),
                const SizedBox(width: 8),
                _MapTypeTile(
                  title: 'Satellite',
                  icon: Icons.satellite_alt_rounded,
                  mode: _MapTypeMode.satellite,
                  selected: selectedMode == _MapTypeMode.satellite,
                  enabled: mapSourceAvailable,
                  onTap: () => selectMode(_MapTypeMode.satellite),
                ),
                const SizedBox(width: 8),
                _MapTypeTile(
                  title: 'Relief',
                  icon: Icons.terrain_rounded,
                  mode: _MapTypeMode.relief,
                  selected: selectedMode == _MapTypeMode.relief,
                  enabled: mapSourceAvailable,
                  onTap: () => selectMode(_MapTypeMode.relief),
                ),
              ],
            ),
            if (!mapSourceAvailable)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Un fond cartographique de base est nécessaire pour changer de vue.',
                  style: context.tt.bodySmall?.copyWith(color: context.cs.onSurfaceVariant),
                ),
              ),
            const SectionTitle('Apparence'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in MapStyleChoice.values)
                    ChoiceChip(
                      label: Text(tr(m.label)),
                      selected: s.mapStyle == m,
                      onSelected: (_) => ctrl.update((x) => x.copyWith(mapStyle: m)),
                    ),
                ],
              ),
            ),
            const SectionTitle('Informations à afficher'),
            SwitchRow(title: 'Bâtiments', value: s.showBuildings, onChanged: (v) => ctrl.update((x) => x.copyWith(showBuildings: v))),
            SwitchRow(title: 'Lieux et points d’intérêt', value: s.showPoi, onChanged: (v) => ctrl.update((x) => x.copyWith(showPoi: v))),
            SwitchRow(title: 'Transports en commun', subtitle: 'Lignes et arrêts disponibles dans la zone', value: s.showTransit, onChanged: (v) => ctrl.update((x) => x.copyWith(showTransit: v))),
            SwitchRow(title: 'Hôtels', value: s.showHotels, onChanged: (v) => ctrl.update((x) => x.copyWith(showHotels: v))),
            SwitchRow(title: 'Restaurants', value: s.showRestaurants, onChanged: (v) => ctrl.update((x) => x.copyWith(showRestaurants: v))),
            SwitchRow(title: 'Sites touristiques', value: s.showTourismSites, onChanged: (v) => ctrl.update((x) => x.copyWith(showTourismSites: v))),
            SwitchRow(title: 'Pistes cyclables', value: s.showCycleways, onChanged: (v) => ctrl.update((x) => x.copyWith(showCycleways: v))),
            SwitchRow(title: 'Trafic et signalements', subtitle: 'Événements disponibles depuis la source configurée', value: s.showTrafficEvents, onChanged: (v) => ctrl.update((x) => x.copyWith(showTrafficEvents: v))),
            const Divider(height: 28),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: const Icon(Icons.public_rounded),
              title: const Text('Sources et crédits cartographiques'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('© Contributeurs OpenStreetMap · ODbL'),
                  if (config.tilesAttribution.trim().isNotEmpty) Text(config.tilesAttribution.trim()),
                  if (s.showSatellite) const Text('Imagerie : Copernicus Sentinel-2 · EOX et orthophotographies IGN (Licence Ouverte).'),
                  if (s.showRelief) const Text('Relief : © Mapterhorn · données d’altitude ouvertes.'),
                  const Text('Données de transports en commun : OpenStreetMap · Transitous'),
                ],
              ),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => launchUrl(
                Uri.parse(s.showRelief ? 'https://mapterhorn.com/attribution' : AppConfig.osmCopyrightUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapTypeTile extends StatelessWidget {
  const _MapTypeTile({
    required this.title,
    required this.icon,
    required this.mode,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String title;
  final IconData icon;
  final _MapTypeMode mode;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Expanded(
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Material(
          color: selected ? cs.secondaryContainer : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 62,
                      width: double.infinity,
                      child: CustomPaint(painter: _MapTypePreviewPainter(mode)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(selected ? Icons.check_circle_rounded : icon, size: 15, color: selected ? cs.primary : cs.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          tr(title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.tt.labelMedium?.copyWith(fontWeight: selected ? FontWeight.w800 : FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapTypePreviewPainter extends CustomPainter {
  const _MapTypePreviewPainter(this.mode);

  final _MapTypeMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final background = switch (mode) {
      _MapTypeMode.standard => const Color(0xFFE8ECE5),
      _MapTypeMode.satellite => const Color(0xFF687C55),
      _MapTypeMode.relief => const Color(0xFFD8DED2),
    };
    canvas.drawRect(bounds, Paint()..color = background);

    if (mode == _MapTypeMode.standard) {
      final water = Path()
        ..moveTo(size.width * 0.70, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height * 0.55)
        ..quadraticBezierTo(size.width * 0.78, size.height * 0.45, size.width * 0.70, size.height * 0.22)
        ..close();
      canvas.drawPath(water, Paint()..color = const Color(0xFF9FCBE1));
      final park = RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.04, size.height * 0.05, size.width * 0.25, size.height * 0.35),
        const Radius.circular(7),
      );
      canvas.drawRRect(park, Paint()..color = const Color(0xFFB7D2A9));
      for (var i = 0; i < 6; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * (0.36 + (i % 3) * 0.12), size.height * (0.10 + (i ~/ 3) * 0.48), 9, 8),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFD5D8D1),
        );
      }
    } else if (mode == _MapTypeMode.satellite) {
      final fields = [
        Rect.fromLTWH(size.width * 0.02, size.height * 0.06, size.width * 0.31, size.height * 0.42),
        Rect.fromLTWH(size.width * 0.38, size.height * 0.08, size.width * 0.25, size.height * 0.38),
        Rect.fromLTWH(size.width * 0.68, size.height * 0.12, size.width * 0.28, size.height * 0.42),
        Rect.fromLTWH(size.width * 0.10, size.height * 0.58, size.width * 0.38, size.height * 0.34),
      ];
      for (var i = 0; i < fields.length; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(fields[i], const Radius.circular(4)),
          Paint()..color = i.isEven ? const Color(0xFF7F9161) : const Color(0xFF9A9D6C),
        );
      }
    } else {
      final contours = Paint()
        ..color = const Color(0xFF9BA98D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1;
      for (var i = 0; i < 5; i++) {
        final path = Path()
          ..addOval(Rect.fromCenter(
            center: Offset(size.width * (0.28 + i * 0.12), size.height * (0.52 - i * 0.03)),
            width: size.width * (0.28 + i * 0.11),
            height: size.height * (0.25 + i * 0.08),
          ));
        canvas.drawPath(path, contours);
      }
      canvas.drawPath(
        Path()
          ..moveTo(0, size.height * 0.9)
          ..quadraticBezierTo(size.width * 0.35, size.height * 0.1, size.width * 0.72, size.height * 0.6)
          ..lineTo(size.width, size.height * 0.15)
          ..lineTo(size.width, size.height)
          ..close(),
        Paint()..color = const Color(0x446B765F),
      );
    }

    final mainRoad = Paint()
      ..color = mode == _MapTypeMode.satellite ? const Color(0xFFE5D9C1) : const Color(0xFFFFFFFF)
      ..strokeWidth = mode == _MapTypeMode.relief ? 4 : 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(-4, size.height * 0.82)
      ..cubicTo(size.width * 0.23, size.height * 0.55, size.width * 0.47, size.height * 0.65, size.width + 4, size.height * 0.20);
    canvas.drawPath(path, mainRoad);
    final centerLine = Paint()
      ..color = mode == _MapTypeMode.satellite ? const Color(0xFFB5A989) : const Color(0xFFE4B86E)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, centerLine);
  }

  @override
  bool shouldRepaint(covariant _MapTypePreviewPainter oldDelegate) => oldDelegate.mode != mode;
}

/// Pastille de vitesse instantanée (valeur GPS, sans limite de vitesse : celle-ci n'apparaît qu'en navigation).
class _LiveSpeedChip extends StatelessWidget {
  const _LiveSpeedChip({required this.speedMps, required this.units, this.unavailable = false});

  /// Null : pas de mesure fiable (position ancienne ou imprécise).
  final double? speedMps;
  final Units units;

  /// Localisation refusée ou désactivée.
  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Sous 1,5 km/h, la vitesse GPS n'est que du bruit : on affiche 0.
    final v = speedMps;
    final shown = v == null ? null : (v * 3.6 < 1.5 ? 0.0 : v);
    final label = unavailable ? tr('Localisation désactivée') : (shown == null ? '—' : formatSpeed(shown, units));
    return Semantics(
      label: tr('Vitesse actuelle'),
      child: Material(
        color: context.sc.panel,
        elevation: 4,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(unavailable ? Icons.location_off_rounded : Icons.speed_rounded, size: 18, color: unavailable ? cs.error : cs.primary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: unavailable ? 13 : 16, color: cs.onSurface, fontFeatures: const [FontFeature.tabularFigures()])),
          ]),
        ),
      ),
    );
  }
}
