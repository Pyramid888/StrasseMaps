import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:strasse/app/theme/app_theme.dart';
import 'package:strasse/core/i18n/tr_text.dart';
import 'package:strasse/app/widgets/common.dart';
import 'package:strasse/core/core.dart';
import 'package:strasse/data/providers/providers.dart';
import 'package:strasse/domain/domain.dart';
import 'package:strasse/features/navigation/navigation_controller.dart';
import 'package:strasse/features/navigation/navigation_page.dart';

/// Mini-fenêtre de guidage déplaçable. Sa position initiale évite la barre d'onglets.
class NavigationMiniOverlay extends ConsumerStatefulWidget {
  const NavigationMiniOverlay({super.key, required this.navigatorKey});

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  ConsumerState<NavigationMiniOverlay> createState() => _NavigationMiniOverlayState();
}

class _NavigationMiniOverlayState extends ConsumerState<NavigationMiniOverlay> {
  double? _left;
  double? _top;

  @override
  Widget build(BuildContext context) {
    final args = ref.watch(navigationMiniArgsProvider);
    if (args == null) return const SizedBox.shrink();

    final navigation = ref.watch(navigationControllerProvider(args));
    if (navigation.phase == NavPhase.stopped) return const SizedBox.shrink();

    final maneuver = navigation.nextManeuver;
    final update = navigation.update;
    final arrived = navigation.phase == NavPhase.arrived;
    final icon = maneuver == null ? Icons.navigation_rounded : maneuverIcon(maneuver.type);
    final instruction = arrived
        ? 'Vous êtes arrivé à ${args.destination.title}'
        : (maneuver?.instruction ?? 'Guidage en cours');

    void reopen() {
      widget.navigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => NavigationPage(
            route: args.route,
            destination: args.destination,
            via: args.via,
            prefs: args.prefs,
            originName: args.originName,
            args: args,
          ),
        ),
      );
    }

    Future<void> stop() async {
      if (!arrived) {
        final confirmed = await confirm(
          context,
          title: 'Terminer le guidage ?',
          message: 'La navigation sera arrêtée.',
          confirmLabel: 'Terminer',
          destructive: true,
        );
        if (!confirmed) return;
        await ref.read(navigationControllerProvider(args).notifier).stop();
      }
      ref.read(navigationMiniArgsProvider.notifier).state = null;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
          return const SizedBox.shrink();
        }
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        final width = math.min(420.0, math.max(190.0, maxWidth - 16));
        const cardHeight = 96.0;
        const inset = 8.0;
        final maxLeft = math.max(inset, maxWidth - width - inset);
        final maxTop = math.max(inset, maxHeight - cardHeight - MediaQuery.paddingOf(context).bottom - 88);
        final initialLeft = maxLeft;
        final initialTop = maxTop;
        final left = (_left ?? initialLeft).clamp(inset, maxLeft).toDouble();
        final top = (_top ?? initialTop).clamp(inset, maxTop).toDouble();

        return SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: left,
                top: top,
                width: width,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (details) {
                    setState(() {
                      _left = (left + details.delta.dx).clamp(inset, maxLeft).toDouble();
                      _top = (top + details.delta.dy).clamp(inset, maxTop).toDouble();
                    });
                  },
                  child: Material(
                    color: const Color(0xFF1C2125),
                    elevation: 18,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: reopen,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(7, 9, 4, 9),
                        child: Row(
                          children: [
                            const Icon(Icons.drag_indicator_rounded, color: Colors.white54, size: 19),
                            const SizedBox(width: 3),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: context.cs.primary,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(icon, color: context.cs.onPrimary, size: 24),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    arrived ? 'Arrivée' : 'Guidage · ${args.destination.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    instruction,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                  if (update != null && !arrived)
                                    Text(
                                      '${formatDuration(update.remainingS)} · ${formatDistance(update.remainingM, ref.watch(settingsProvider.select((s) => s.units)))}',
                                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Revenir au guidage',
                              onPressed: reopen,
                              color: Colors.white,
                              icon: const Icon(Icons.open_in_full_rounded),
                            ),
                            IconButton(
                              tooltip: arrived ? 'Fermer' : 'Terminer le guidage',
                              onPressed: stop,
                              color: Colors.white,
                              icon: Icon(arrived ? Icons.close_rounded : Icons.stop_circle_outlined),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
