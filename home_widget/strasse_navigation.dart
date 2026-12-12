import 'package:flutter/material.dart';
import 'package:home_widget_generator/home_widget_generator.dart';
import 'package:strasse/features/widgets/navigation_widget_interactions.dart';

@HomeWidget(
  name: 'StrasseNavigationWidget',
  description: 'Carte, favoris, parcours et musique Strasse',
  widgetUrl: 'strasse-widget://widget/map',
  onInteraction: onStrasseNavigationInteraction,
  iOS: HomeWidgetIOSConfiguration(
    groupId: 'group.com.pyramid.strasse',
    supportedFamilies: [
      HWWidgetFamily.systemSmall,
      HWWidgetFamily.systemMedium,
    ],
  ),
  android: HomeWidgetAndroidConfiguration(
    minWidth: 110,
    minHeight: 110,
    minResizeWidth: 110,
    minResizeHeight: 110,
    maxResizeWidth: 250,
    maxResizeHeight: 110,
    targetCellWidth: 2,
    targetCellHeight: 2,
    resizeMode: HWAndroidResizeMode.horizontal,
    widgetCategory: HWAndroidWidgetCategory.homeScreen,
    updatePeriodMillis: 1800000,
  ),
  widget: HWText.fixed('Strasse'),,
)
class StrasseNavigation {}
