import 'package:strasse/src/home_widget/strasse_navigation.home_widget.dart';

/// Handles controls that can run inside the native widget without opening Strasse.
@pragma('vm:entry-point')
Future<void> onStrasseNavigationInteraction(
  StrasseNavigationInteraction interaction,
) async {
  final view = switch (interaction) {
    StrasseNavigationHomeFavoritesInteraction() => 'home',
    StrasseNavigationHomeMusicInteraction() => 'home',
    StrasseNavigationHomeRecordInteraction() => 'home',
    StrasseNavigationSmallHomeFavoritesInteraction() => 'home',
    StrasseNavigationSmallHomeMusicInteraction() => 'home',
    StrasseNavigationSmallHomeRecordInteraction() => 'home',
    StrasseNavigationSmallFavoritesInteraction() => 'favorites',
    StrasseNavigationSmallRecordInteraction() => 'record',
    StrasseNavigationSmallMusicInteraction() => 'music',
    StrasseNavigationCompactFavoritesInteraction() => 'favorites',
    StrasseNavigationCompactRecordInteraction() => 'record',
    StrasseNavigationCompactMusicInteraction() => 'music',
    StrasseNavigationFavoritesInteraction() => 'favorites',
    StrasseNavigationRecordInteraction() => 'record',
    StrasseNavigationMusicInteraction() => 'music',
  };

  await StrasseNavigationHomeWidget.saveData(
    favoritesVisible: view == 'favorites',
    musicVisible: view == 'music',
    recordMenuVisible: view == 'record',
  );
  await StrasseNavigationHomeWidget.updateWidget();
}
