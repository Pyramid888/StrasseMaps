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
  widget: HWColumn(
    crossAxisAlignment: HWCrossAxisAlignment.start,
    spacing: 6,
    children: [
      HWColumn(
        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
        children: [
          HWText(
            HWString('locationLabel', defaultValue: 'Ma position'),
            style: HWRoleTextStyle(
              role: HWTextStyleRole.title,
              fontWeight: HWFontWeight.bold,
            ),
          ),
          HWText.fixed(
            'STRASSE',
            style: HWRoleTextStyle(
              role: HWTextStyleRole.caption,
              fontWeight: HWFontWeight.bold,
            ),
          ),
        ],
      ),
      HWDataExists(
        data: HWImageData('mapPreview'),
        whenPresent: HWImage(
          HWImageData('mapPreview'),
          width: 210,
          height: 92,
          fit: HWImageFit.cover,
          semanticLabel: 'Carte Strasse autour de votre position',
        ),
        whenAbsent: HWColoredBox(
          color: HWColor.fixed(0xFFE9EEF0),
          child: HWText.fixed(
            'Carte en attente de position',
            style: HWRoleTextStyle(role: HWTextStyleRole.caption),
          ),
        ),
      ),
      HWBoolConditional(
        data: HWBool('navigationActive', defaultValue: false),
        whenTrue: HWColumn(
          crossAxisAlignment: HWCrossAxisAlignment.start,
          spacing: 3,
          children: [
            HWText(
              HWString('destination', defaultValue: 'Guidage en cours'),
              style: HWRoleTextStyle(
                role: HWTextStyleRole.headline,
                fontWeight: HWFontWeight.bold,
              ),
            ),
            HWText(
              HWString('nextTurn', defaultValue: 'En attente du GPS'),
              style: HWRoleTextStyle(role: HWTextStyleRole.body),
            ),
            HWColumn(
              mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
              children: [
                HWText(
                  HWString('distanceToTurn', defaultValue: '—'),
                  style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                ),
                HWLink(
                  'navigationStop',
                  url: 'strasse-widget://widget/navigation-stop',
                  child: HWText.fixed(
                    'Arrêter',
                    style: HWRoleTextStyle(
                      role: HWTextStyleRole.callout,
                      fontWeight: HWFontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        whenFalse: HWBoolConditional(
          data: HWBool('recordingActive', defaultValue: false),
          whenTrue: HWColumn(
            crossAxisAlignment: HWCrossAxisAlignment.start,
            spacing: 3,
            children: [
              HWText(
                HWString('recordingMode', defaultValue: 'Enregistrement en cours'),
                style: HWRoleTextStyle(
                  role: HWTextStyleRole.headline,
                  fontWeight: HWFontWeight.bold,
                ),
              ),
              HWColumn(
                mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                children: [
                  HWText(HWString('recordingDistance', defaultValue: '0,00 km')),
                  HWText(HWString('recordingDuration', defaultValue: '00:00')),
                ],
              ),
              HWColumn(
                mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                children: [
                  HWText(HWString('recordingSpeed', defaultValue: '0,0 km/h')),
                  HWText(HWString('recordingElevation', defaultValue: 'D+ 0 m')),
                ],
              ),
              HWColumn(
                mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                children: [
                  HWLink(
                    'recordStopSave',
                    url: 'strasse-widget://widget/record-stop-save',
                    child: HWText.fixed(
                      'Arrêter et enregistrer',
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.callout,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                  ),
                  HWLink(
                    'recordStopDiscard',
                    url: 'strasse-widget://widget/record-stop-discard',
                    child: HWText.fixed(
                      'Abandonner',
                      style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                    ),
                  ),
                ],
              ),
            ],
          ),
          whenFalse: HWBoolConditional(
            data: HWBool('favoritesVisible', defaultValue: false),
            whenTrue: HWColumn(
              crossAxisAlignment: HWCrossAxisAlignment.start,
              spacing: 5,
              children: [
                HWColumn(
                  mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                  children: [
                    HWText.fixed(
                      'Favoris enregistrés',
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.headline,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                    HWButton(
                      'homeFavorites',
                      child: HWText.fixed('← Accueil'),
                    ),
                  ],
                ),
                HWColumn.builder(
                  'favorites',
                  maxItems: 4,
                  spacing: 4,
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  item: HWLink(
                    'favorite',
                    url: 'strasse-widget://widget/favorite',
                    data: [
                      HWPayload('name', HWItemData(HWString('name', defaultValue: 'Lieu enregistré'))),
                      HWPayload('lat', HWItemData(HWDouble('lat', defaultValue: 0))),
                      HWPayload('lon', HWItemData(HWDouble('lon', defaultValue: 0))),
                      HWPayload('address', HWItemData(HWString('address', defaultValue: ''))),
                      HWPayload('category', HWItemData(HWString('category', defaultValue: ''))),
                    ],
                    child: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        HWIcon(
                          HWIconData.fixed(Icons.star_rounded),
                          size: 18,
                        ),
                        HWColumn(
                          crossAxisAlignment: HWCrossAxisAlignment.start,
                          spacing: 1,
                          children: [
                            HWText(
                              HWItemData(HWString('name', defaultValue: 'Lieu enregistré')),
                              style: HWRoleTextStyle(
                                role: HWTextStyleRole.callout,
                                fontWeight: HWFontWeight.bold,
                              ),
                            ),
                            HWText(
                              HWItemData(HWString('address', defaultValue: '')),
                              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  whenEmpty: HWText.fixed('Aucun favori enregistré.'),
                ),
              ],
            ),
            whenFalse: HWBoolConditional(
              data: HWBool('musicVisible', defaultValue: false),
              whenTrue: HWColumn(
                crossAxisAlignment: HWCrossAxisAlignment.start,
                spacing: 5,
                children: [
                  HWColumn(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWText.fixed(
                        'Musique',
                        style: HWRoleTextStyle(
                          role: HWTextStyleRole.headline,
                          fontWeight: HWFontWeight.bold,
                        ),
                      ),
                      HWButton('homeMusic', child: HWText.fixed('← Accueil')),
                    ],
                  ),
                  HWText(
                    HWString('musicTrack', defaultValue: 'Aucune lecture en cours'),
                    style: HWRoleTextStyle(role: HWTextStyleRole.body),
                  ),
                  HWLink('musicPlay', url: 'strasse-widget://widget/music?source=preferred&action=toggle', child: HWText.fixed('Lecture / Pause')),
                  HWColumn(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWLink('musicSystem', url: 'strasse-widget://widget/music?source=system', child: HWText.fixed('En cours')),
                      HWLink('musicDeezer', url: 'strasse-widget://widget/music?source=deezer', child: HWText.fixed('Deezer')),
                      HWLink('musicLocal', url: 'strasse-widget://widget/music?source=local', child: HWText.fixed('Locaux')),
                      HWLink('musicCustom', url: 'strasse-widget://widget/music?source=custom', child: HWText.fixed('Personnalisé')),
                    ],
                  ),
                ],
              ),
              whenFalse: HWBoolConditional(
                data: HWBool('recordMenuVisible', defaultValue: false),
                whenTrue: HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    HWColumn(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWText.fixed(
                          'Enregistrer un trajet',
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.headline,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton('homeRecord', child: HWText.fixed('← Accueil')),
                      ],
                    ),
                    HWColumn(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWLink('recordWalk', url: 'strasse-widget://widget/record?activity=walking', child: HWText.fixed('Marche')),
                        HWLink('recordBike', url: 'strasse-widget://widget/record?activity=cycling', child: HWText.fixed('Vélo')),
                        HWLink('recordRun', url: 'strasse-widget://widget/record?activity=running', child: HWText.fixed('Course')),
                      ],
                    ),
                  ],
                ),
                whenFalse: HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    HWText(
                      HWString('status', defaultValue: 'Prêt à partir'),
                      style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                    ),
                    HWColumn(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWButton(
                          'favorites',
                          child: HWText.fixed('★ Favoris'),
                        ),
                        HWButton(
                          'record',
                          child: HWText.fixed('● Parcours'),
                        ),
                        HWLink(
                          'search',
                          url: 'strasse-widget://widget/search',
                          child: HWText.fixed('⌕ Recherche'),
                        ),
                        HWButton(
                          'music',
                          child: HWText.fixed('♫ Musique'),
                        ),
                      ],
                    ),
                    HWText(
                      HWString('musicTrack', defaultValue: ''),
                      style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      HWText(
        HWString('mapAttribution', defaultValue: '© OpenStreetMap contributors'),
        style: HWRoleTextStyle(role: HWTextStyleRole.caption),
      ),
    ],
  ),
)
class StrasseNavigation {}
