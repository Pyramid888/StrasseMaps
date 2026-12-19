import 'dart:typed_data';

import 'package:flutter/painting.dart' show MemoryImage;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:strasse/domain/domain.dart';
import 'package:strasse/core/i18n/translator.dart';
import 'package:strasse/src/home_widget/strasse_navigation.home_widget.dart';

/// Incrémenté lorsqu'un widget demande d'ouvrir la recherche rapide dans l'onglet Carte.
final homeWidgetSearchRequestProvider = StateProvider<int>((ref) => 0);

/// Requête de changement de source musicale venant du widget.
class HomeWidgetMusicRequest {
  const HomeWidgetMusicRequest({required this.source, required this.nonce, this.action = 'open'});

  final String source;
  final int nonce;
  final String action;
}

final homeWidgetMusicRequestProvider = StateProvider<HomeWidgetMusicRequest?>((ref) => null);

/// Synchronisation des données de l'application vers les widgets iOS et Android.
abstract final class NavigationWidgetSync {
  static const appGroupId = 'group.com.pyramid.strasse';

  static Stream<StrasseNavigationLaunch> get launches => StrasseNavigationHomeWidget.launches();

  static bool isWidgetUri(Uri uri) {
    final hasHomeWidgetMarker = uri.query.split('&').any((parameter) {
      final name = parameter.split('=').first;
      return name == 'homeWidget';
    });
    return uri.scheme == 'strasse-widget' &&
        uri.host == 'widget' &&
        hasHomeWidgetMarker;
  }

  static bool isQuickSearchUri(Uri uri) =>
      isWidgetUri(uri) && uri.path == '/search';

  /// The 2×2 iOS widget has one global tap target. Resolve its current view
  /// from the shared widget store so that tap opens the matching Strasse page.
  static Future<String> smallWidgetDestination() async {
    final values = await Future.wait<bool?>([
      HomeWidget.getWidgetData<bool>('navigationActive', defaultValue: false),
      HomeWidget.getWidgetData<bool>('recordingActive', defaultValue: false),
      HomeWidget.getWidgetData<bool>('favoritesVisible', defaultValue: false),
      HomeWidget.getWidgetData<bool>('musicVisible', defaultValue: false),
      HomeWidget.getWidgetData<bool>('recordMenuVisible', defaultValue: false),
    ]);
    if (values[0] == true) return 'map';
    if (values[1] == true) return 'recording';
    if (values[2] == true) return 'favorites';
    if (values[3] == true) return 'music';
    if (values[4] == true) return 'recording';
    return 'search';
  }

  static Future<void> updateLabels() async {
    try {
      await StrasseNavigationHomeWidget.saveData(
        widgetFavorites: tr('Favoris'),
        widgetMusic: tr('Musique'),
        widgetRoutes: tr('Trajets'),
        widgetSearch: tr('Rechercher'),
        widgetStop: tr('Arrêter'),
        widgetSave: tr('Enregistrer'),
        widgetSystem: tr('Système'),
        widgetCustom: tr('Personnalisé'),
        widgetWalking: tr('Marche'),
        widgetCycling: tr('Vélo'),
        widgetRunning: tr('Démarrer'),
        widgetLocalMusic: tr('Musique locale'),
        widgetPlaying: tr('Lecture'),
        widgetDeezer: tr('Deezer'),
        widgetMap: tr('Carte'),
        widgetNoResults: tr('Aucun résultat'),
        widgetPlayPause: tr('Lecture'),
        widgetPrevious: tr('Précédent'),
        widgetNext: tr('Suivant'),
        widgetTapGuidance: tr('Touchez le widget pour afficher le guidage'),
        widgetTapManageRoute: tr('Touchez le widget pour gérer le parcours'),
        widgetTapChooseFavorite: tr('Touchez le widget pour choisir un favori'),
        widgetTapOpenPlayer: tr('Touchez le widget pour ouvrir le lecteur'),
        widgetActivities: tr('Marche · Vélo · Course'),
        widgetTapStart: tr('Touchez le widget pour démarrer'),
        widgetRecordTitle: tr('Enregistrer un trajet'),
        widgetNoFavorite: tr('Aucun autre favori'),
        widgetSavedFavorites: tr('Mes lieux enregistrés'),
        widgetPendingPosition: tr('En attente de la position…'),
        widgetDiscard: tr('Arrêter'),
        widgetHome: '← ' + tr('Accueil'),
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // Les libellés de widget ne doivent jamais bloquer l'application.
    }
  }

  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      await StrasseNavigationHomeWidget.registerInteractivity();
      await updateLabels();
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // Un échec du widget ne doit jamais bloquer le démarrage ou le guidage.
    }
  }

  static Future<void> update({
    required String status,
    required String destination,
    required String eta,
    required String nextTurn,
    required String distanceToTurn,
    required String remainingDistance,
  }) async {
    try {
      await StrasseNavigationHomeWidget.saveData(
        destination: destination,
        eta: eta,
        nextTurn: nextTurn,
        distanceToTurn: distanceToTurn,
        remainingDistance: remainingDistance,
        navigationActive: true,
        recordingActive: false,
        favoritesVisible: false,
        musicVisible: false,
        recordMenuVisible: false,
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // Les limites de rafraîchissement du système ne doivent pas perturber la navigation.
    }
  }

  static Future<void> endNavigation() async {
    try {
      await StrasseNavigationHomeWidget.saveData(
        navigationActive: false,
        destination: 'Où souhaitez-vous aller ?',
        nextTurn: 'Aucun guidage actif',
        distanceToTurn: '—',
        remainingDistance: '—',
        eta: '—',
        favoritesVisible: false,
        musicVisible: false,
        recordMenuVisible: false,
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {}
  }

  static Future<void> updateLocationLabel(String label, {String city = ''}) async {
    final value = label.trim();
    if (value.isEmpty) return;
    try {
      await StrasseNavigationHomeWidget.saveData(locationLabel: value, locationCity: city);
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {}
  }

  static Future<void> updateFavorites(List<Favorite> favorites) async {
    try {
      final visible = favorites.where((item) => !item.deleted).take(4).toList();
      Favorite? at(int index) => index < visible.length ? visible[index] : null;
      await StrasseNavigationHomeWidget.saveData(
        favorite0Enabled: at(0) != null,
        favorite0Name: at(0)?.name.isNotEmpty == true ? at(0)!.name : 'Lieu enregistré',
        favorite0Lat: at(0)?.point.lat ?? 0,
        favorite0Lon: at(0)?.point.lon ?? 0,
        favorite0Address: at(0)?.address ?? at(0)?.category ?? '',
        favorite0Category: at(0)?.category ?? '',
        favorite1Enabled: at(1) != null,
        favorite1Name: at(1)?.name.isNotEmpty == true ? at(1)!.name : 'Lieu enregistré',
        favorite1Lat: at(1)?.point.lat ?? 0,
        favorite1Lon: at(1)?.point.lon ?? 0,
        favorite1Address: at(1)?.address ?? at(1)?.category ?? '',
        favorite1Category: at(1)?.category ?? '',
        favorite2Enabled: at(2) != null,
        favorite2Name: at(2)?.name.isNotEmpty == true ? at(2)!.name : 'Lieu enregistré',
        favorite2Lat: at(2)?.point.lat ?? 0,
        favorite2Lon: at(2)?.point.lon ?? 0,
        favorite2Address: at(2)?.address ?? at(2)?.category ?? '',
        favorite2Category: at(2)?.category ?? '',
        favorite3Enabled: at(3) != null,
        favorite3Name: at(3)?.name.isNotEmpty == true ? at(3)!.name : 'Lieu enregistré',
        favorite3Lat: at(3)?.point.lat ?? 0,
        favorite3Lon: at(3)?.point.lon ?? 0,
        favorite3Address: at(3)?.address ?? at(3)?.category ?? '',
        favorite3Category: at(3)?.category ?? '',
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // Une liste de favoris indisponible ne doit jamais empêcher l'ouverture de l'application.
    }
  }

  static Future<void> updateNearbyPlaces(List<Poi> places) async {
    final names = places
        .where((poi) => poi.place.name.trim().isNotEmpty)
        .take(2)
        .map((poi) => poi.place.name.trim())
        .toList(growable: false);
    final summary = names.isEmpty
        ? 'Aucun lieu proche trouvé'
        : names.join(' · ');
    try {
      await StrasseNavigationHomeWidget.saveData(nearbySummary: summary);
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // A POI lookup failure never affects map tracking or navigation.
    }
  }

  static Future<void> updateRecording({
    required bool active,
    String mode = 'Enregistrement en cours',
    String distance = '0,00 km',
    String speed = '0,0 km/h',
    String elevation = 'D+ 0 m',
    String duration = '00:00',
  }) async {
    try {
      await StrasseNavigationHomeWidget.saveData(
        recordingActive: active,
        navigationActive: false,
        favoritesVisible: false,
        musicVisible: false,
        recordMenuVisible: false,
        recordingMode: mode,
        recordingDistance: distance,
        recordingSpeed: speed,
        recordingElevation: elevation,
        recordingDuration: duration,
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // L'enregistrement GPS continue même si le widget ne peut pas être actualisé.
    }
  }

  static Future<void> updateMusic({
    required String title,
    required String source,
    required bool playing,
  }) async {
    final label = title.trim().isEmpty
        ? (playing ? 'Lecture en cours' : 'Aucune lecture en cours')
        : '$title · $source';
    try {
      await StrasseNavigationHomeWidget.saveData(musicTrack: label);
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {}
  }

  /// L'image est stockée localement et partagée avec WidgetKit / Glance.
  static Future<void> updateMapPreview(
    Uint8List png, {
    String attribution = '© OpenStreetMap contributors',
  }) async {
    if (png.isEmpty) return;
    try {
      await StrasseNavigationHomeWidget.saveData(
        mapPreview: MemoryImage(png),
        mapAttribution: attribution,
      );
      await StrasseNavigationHomeWidget.updateWidget();
    } catch (_) {
      // L'aperçu cartographique n'interrompt jamais le suivi GPS.
    }
  }
}
