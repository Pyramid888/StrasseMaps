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
                HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                HWBoolConditional(
                  data: HWBool('favorite0Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite0',
                    url: 'strasse-widget://widget/favorite',
                    data: [
                      HWPayload('name', HWString('favorite0Name', defaultValue: 'Lieu enregistré')),
                      HWPayload('lat', HWDouble('favorite0Lat', defaultValue: 0)),
                      HWPayload('lon', HWDouble('favorite0Lon', defaultValue: 0)),
                      HWPayload('address', HWString('favorite0Address', defaultValue: '')),
                      HWPayload('category', HWString('favorite0Category', defaultValue: '')),
                    ],
                    child: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        HWText(
                          HWString('favorite0Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWText(
                          HWString('favorite0Address', defaultValue: ''),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ],
                    ),
                  ),
                  whenFalse: HWText.fixed(''),
                ),
                HWBoolConditional(
                  data: HWBool('favorite1Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite1',
                    url: 'strasse-widget://widget/favorite',
                    data: [
                      HWPayload('name', HWString('favorite1Name', defaultValue: 'Lieu enregistré')),
                      HWPayload('lat', HWDouble('favorite1Lat', defaultValue: 0)),
                      HWPayload('lon', HWDouble('favorite1Lon', defaultValue: 0)),
                      HWPayload('address', HWString('favorite1Address', defaultValue: '')),
                      HWPayload('category', HWString('favorite1Category', defaultValue: '')),
                    ],
                    child: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        HWText(
                          HWString('favorite1Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWText(
                          HWString('favorite1Address', defaultValue: ''),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ],
                    ),
                  ),
                  whenFalse: HWText.fixed(''),
                ),
                HWBoolConditional(
                  data: HWBool('favorite2Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite2',
                    url: 'strasse-widget://widget/favorite',
                    data: [
                      HWPayload('name', HWString('favorite2Name', defaultValue: 'Lieu enregistré')),
                      HWPayload('lat', HWDouble('favorite2Lat', defaultValue: 0)),
                      HWPayload('lon', HWDouble('favorite2Lon', defaultValue: 0)),
                      HWPayload('address', HWString('favorite2Address', defaultValue: '')),
                      HWPayload('category', HWString('favorite2Category', defaultValue: '')),
                    ],
                    child: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        HWText(
                          HWString('favorite2Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWText(
                          HWString('favorite2Address', defaultValue: ''),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ],
                    ),
                  ),
                  whenFalse: HWText.fixed(''),
                ),
                HWBoolConditional(
                  data: HWBool('favorite3Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite3',
                    url: 'strasse-widget://widget/favorite',
                    data: [
                      HWPayload('name', HWString('favorite3Name', defaultValue: 'Lieu enregistré')),
                      HWPayload('lat', HWDouble('favorite3Lat', defaultValue: 0)),
                      HWPayload('lon', HWDouble('favorite3Lon', defaultValue: 0)),
                      HWPayload('address', HWString('favorite3Address', defaultValue: '')),
                      HWPayload('category', HWString('favorite3Category', defaultValue: '')),
                    ],
                    child: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        HWText(
                          HWString('favorite3Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWText(
                          HWString('favorite3Address', defaultValue: ''),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ],
                    ),
                  ),
                  whenFalse: HWText.fixed(''),
                )
                  ],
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
