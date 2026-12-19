import 'package:flutter/material.dart';
import 'package:home_widget_generator/home_widget_generator.dart';
import 'package:strasse/features/widgets/navigation_widget_interactions.dart';

@HomeWidget(
  name: 'StrasseNavigationWidget',
  description: 'Carte, favoris, parcours et musique Strasse',
  widgetUrl: 'strasse-widget://widget/small',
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
    maxResizeWidth: 380,
    maxResizeHeight: 110,
    targetCellWidth: 4,
    targetCellHeight: 2,
    resizeMode: HWAndroidResizeMode.horizontal,
    widgetCategory: HWAndroidWidgetCategory.homeScreen,
    updatePeriodMillis: 1800000,
  ),
  widget: HWSizeAdaptive(
    small: HWColumn(
      crossAxisAlignment: HWCrossAxisAlignment.start,
      spacing: 4,
      children: [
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
              HWText(
                HWString('distanceToTurn', defaultValue: '—'),
                style: HWRoleTextStyle(role: HWTextStyleRole.caption),
              ),
              HWText(HWString('widgetTapGuidance', defaultValue: 'Tap the widget to open guidance')),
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
                HWRow(
                  mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                  children: [
                    HWText(HWString('recordingDistance', defaultValue: '0,00 km')),
                    HWText(HWString('recordingDuration', defaultValue: '00:00')),
                  ],
                ),
                HWText(HWString('widgetTapManageRoute', defaultValue: 'Tap the widget to manage the recording')),
              ],
            ),
            whenFalse: HWBoolConditional(
              data: HWBool('favoritesVisible', defaultValue: false),
              whenTrue: HWColumn(
                crossAxisAlignment: HWCrossAxisAlignment.start,
                spacing: 3,
                children: [
                  HWRow(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWText(
                        HWString('widgetFavorites', defaultValue: 'Favoris'),
                        style: HWRoleTextStyle(
                          role: HWTextStyleRole.headline,
                          fontWeight: HWFontWeight.bold,
                        ),
                      ),
                      HWButton(
                        'smallHomeFavorites',
                        child: HWText(HWString.fixed('←')),
                      ),
                    ],
                  ),
                  HWBoolConditional(
                    data: HWBool('favorite0Enabled', defaultValue: false),
                    whenTrue: HWText(
                      HWString('favorite0Name', defaultValue: 'Lieu enregistré'),
                      style: HWRoleTextStyle(role: HWTextStyleRole.callout),
                    ),
                    whenFalse: HWText(HWString.fixed('')),
                  ),
                  HWBoolConditional(
                    data: HWBool('favorite1Enabled', defaultValue: false),
                    whenTrue: HWText(
                      HWString('favorite1Name', defaultValue: 'Lieu enregistré'),
                      style: HWRoleTextStyle(role: HWTextStyleRole.callout),
                    ),
                    whenFalse: HWText(HWString('widgetNoFavorite', defaultValue: 'No other favorites')),
                  ),
                  HWText(HWString('widgetTapChooseFavorite', defaultValue: 'Tap the widget to choose a favorite')),
                ],
              ),
              whenFalse: HWBoolConditional(
                data: HWBool('musicVisible', defaultValue: false),
                whenTrue: HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    HWRow(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWText(
                          HWString('widgetMusic', defaultValue: 'Musique'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.headline,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton(
                          'smallHomeMusic',
                          child: HWText(HWString.fixed('←')),
                        ),
                      ],
                    ),
                    HWText(
                      HWString('musicTrack', defaultValue: 'Aucune lecture en cours'),
                      style: HWRoleTextStyle(role: HWTextStyleRole.body),
                    ),
                    HWText(HWString('widgetTapOpenPlayer', defaultValue: 'Tap the widget to open the player')),
                  ],
                ),
                whenFalse: HWBoolConditional(
                  data: HWBool('recordMenuVisible', defaultValue: false),
                  whenTrue: HWColumn(
                    crossAxisAlignment: HWCrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      HWRow(
                        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                        children: [
                          HWText(
                            HWString('widgetRoutes', defaultValue: 'Trajets'),
                            style: HWRoleTextStyle(
                              role: HWTextStyleRole.headline,
                              fontWeight: HWFontWeight.bold,
                            ),
                          ),
                          HWButton(
                            'smallHomeRecord',
                            child: HWText(HWString.fixed('←')),
                          ),
                        ],
                      ),
                      HWText(HWString('widgetActivities', defaultValue: 'Walk · Cycle · Run')),
                      HWText(HWString('widgetTapStart', defaultValue: 'Tap the widget to start')),
                    ],
                  ),
                  whenFalse: HWStack(
  fit: HWStackFit.expand,
  children: [
    HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xFFE5EBED),
        borderRadius: HWBorderRadius.circular(20),
        border: HWBoxBorder(thickness: 2.5, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWSizedBox.expand(),
    ),
    HWDataExists(
      data: HWImageData('mapPreview'),
      whenPresent: HWPadding(
        padding: const HWEdgeInsets.all(3),
        child: HWImage(
          HWImageData('mapPreview'),
          fit: HWImageFit.cover,
          semanticLabel: 'Strasse map preview',
        ),
      ),
      whenAbsent: HWSizedBox.shrink(),
    ),
    HWAlign(
      alignment: HWAlignment.topStart,
      child: HWPadding(
        padding: const HWEdgeInsets.all(7),
        child: HWDecoratedBox(
          decoration: HWBoxDecoration(
            color: HWColor.fixed(0xF5FFFFFF),
            borderRadius: HWBorderRadius.circular(10),
            border: HWBoxBorder(thickness: 1, color: HWColor.fixed(0xFF20252A)),
          ),
          child: HWPadding(
            padding: const HWEdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: HWColumn(
              crossAxisAlignment: HWCrossAxisAlignment.start,
              spacing: 0,
              children: [
                HWText(
                  HWString('locationLabel', defaultValue: 'Ma position'),
                  style: HWRoleTextStyle(role: HWTextStyleRole.callout, fontWeight: HWFontWeight.bold),
                ),
                HWText(
                  HWString('locationCity', defaultValue: ''),
                  style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    HWAlign(
      alignment: HWAlignment.bottomCenter,
      child: HWPadding(
        padding: const HWEdgeInsets.only(left: 7, right: 7, bottom: 7),
        child: HWRow(
          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
          crossAxisAlignment: HWCrossAxisAlignment.center,
          children: [
            HWButton(
  'smallFavorites',
  child: HWSizedBox(
    width: 40,
    height: 40,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.star_rounded),
          size: 25,
          color: HWColor.fixed(0xFFF12B43),
          semanticLabel: 'Favorites',
        ),
      ),
    ),
  ),
),
            HWButton(
  'smallRecord',
  child: HWSizedBox(
    width: 44,
    height: 44,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.play_arrow_rounded),
          size: 25,
          color: HWColor.fixed(0xFF4055D6),
          semanticLabel: 'Trips',
        ),
      ),
    ),
  ),
),
            HWLink(
  'smallSearch',
  url: 'strasse-widget://widget/search?compact=ios',
  child: HWSizedBox(
    width: 44,
    height: 44,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.search_rounded),
          size: 25,
          color: HWColor.fixed(0xFF20A85A),
          semanticLabel: 'Search',
        ),
      ),
    ),
  ),
)
          ],
        ),
      ),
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
    medium: HWColumn(
    crossAxisAlignment: HWCrossAxisAlignment.start,
    spacing: 6,
    children: [
      HWRow(
        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
        children: [
          HWColumn(
            crossAxisAlignment: HWCrossAxisAlignment.start,
            spacing: 0,
            children: [
              HWText(
                HWString('locationLabel', defaultValue: 'Ma position'),
                style: HWRoleTextStyle(
                  role: HWTextStyleRole.title,
                  fontWeight: HWFontWeight.bold,
                ),
              ),
              HWText(
                HWString('locationCity', defaultValue: ''),
                style: HWRoleTextStyle(role: HWTextStyleRole.caption),
              ),
            ],
          ),
          HWText(
            HWString.fixed('STRASSE'),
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
          width: 320,
          height: 66,
          fit: HWImageFit.cover,
          semanticLabel: 'Carte Strasse autour de votre position',
        ),
        whenAbsent: HWColoredBox(
          color: HWColor.fixed(0xFFE9EEF0),
          child: HWText(HWString('widgetPendingPosition', defaultValue: 'Waiting for location'),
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
            HWText(
              HWString('distanceToTurn', defaultValue: '—'),
              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
            ),
            HWText(
              HWString('remainingDistance', defaultValue: '—'),
              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
            ),
            HWText(
              HWString('eta', defaultValue: '—'),
              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
            ),
            HWLink(
              'navigationStop',
              url: 'strasse-widget://widget/navigation-stop',
              child: HWText(
                HWString('widgetStop', defaultValue: 'Arrêter'),
                style: HWRoleTextStyle(
                  role: HWTextStyleRole.callout,
                  fontWeight: HWFontWeight.bold,
                ),
              ),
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
                    child: HWText(HWString('widgetSave', defaultValue: 'Save'),
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.callout,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                  ),
                  HWLink(
                    'recordStopDiscard',
                    url: 'strasse-widget://widget/record-stop-discard',
                    child: HWText(HWString('widgetDiscard', defaultValue: 'Stop'),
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
                    HWText(HWString('widgetSavedFavorites', defaultValue: 'Saved favorites'),
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.headline,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                    HWButton(
                      'homeFavorites',
                      child: HWText(HWString('widgetHome', defaultValue: '← Accueil')),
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
                    url: 'strasse-widget://widget/favorite?slot=0',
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
                  whenFalse: HWText(HWString.fixed('')),
                ),
                HWBoolConditional(
                  data: HWBool('favorite1Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite1',
                    url: 'strasse-widget://widget/favorite?slot=1',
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
                  whenFalse: HWText(HWString.fixed('')),
                ),
                HWBoolConditional(
                  data: HWBool('favorite2Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite2',
                    url: 'strasse-widget://widget/favorite?slot=2',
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
                  whenFalse: HWText(HWString.fixed('')),
                ),
                HWBoolConditional(
                  data: HWBool('favorite3Enabled', defaultValue: false),
                  whenTrue: HWLink(
                    'favorite3',
                    url: 'strasse-widget://widget/favorite?slot=3',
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
                  whenFalse: HWText(HWString.fixed('')),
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
                      HWText(HWString('widgetMusic', defaultValue: 'Music'),
                        style: HWRoleTextStyle(
                          role: HWTextStyleRole.headline,
                          fontWeight: HWFontWeight.bold,
                        ),
                      ),
                      HWButton('homeMusic', child: HWText(HWString('widgetHome', defaultValue: '← Accueil'))),
                    ],
                  ),
                  HWText(
                    HWString('musicTrack', defaultValue: 'Aucune lecture en cours'),
                    style: HWRoleTextStyle(role: HWTextStyleRole.body),
                  ),
                  HWRow(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWLink(
                        'musicPrevious',
                        url: 'strasse-widget://widget/music?source=preferred&action=previous',
                        child: HWText(HWString('widgetPrevious', defaultValue: 'Précédent')),
                      ),
                      HWLink(
                        'musicPlay',
                        url: 'strasse-widget://widget/music?source=preferred&action=toggle',
                        child: HWText(HWString('widgetPlayPause', defaultValue: 'Lecture')),
                      ),
                      HWLink(
                        'musicNext',
                        url: 'strasse-widget://widget/music?source=preferred&action=next',
                        child: HWText(HWString('widgetNext', defaultValue: 'Suivant')),
                      ),
                    ],
                  ),
                  HWColumn(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWLink('musicSystem', url: 'strasse-widget://widget/music?source=system', child: HWText(HWString('widgetPlaying', defaultValue: 'Lecture'))),
                      HWLink('musicDeezer', url: 'strasse-widget://widget/music?source=deezer', child: HWText(HWString('widgetDeezer', defaultValue: 'Deezer'))),
                      HWLink('musicLocal', url: 'strasse-widget://widget/music?source=local', child: HWText(HWString('widgetLocalMusic', defaultValue: 'Musique locale'))),
                      HWLink('musicCustom', url: 'strasse-widget://widget/music?source=custom', child: HWText(HWString('widgetCustom', defaultValue: 'Personnalisé'))),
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
                        HWText(HWString('widgetRecordTitle', defaultValue: 'Record a route'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.headline,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton('homeRecord', child: HWText(HWString('widgetHome', defaultValue: '← Accueil'))),
                      ],
                    ),
                    HWColumn(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWLink('recordWalk', url: 'strasse-widget://widget/record?activity=walking', child: HWText(HWString('widgetWalking', defaultValue: 'Marche'))),
                        HWLink('recordBike', url: 'strasse-widget://widget/record?activity=cycling', child: HWText(HWString('widgetCycling', defaultValue: 'Vélo'))),
                        HWLink('recordRun', url: 'strasse-widget://widget/record?activity=running', child: HWText(HWString('widgetRunning', defaultValue: 'Démarrer'))),
                      ],
                    ),
                  ],
                ),
                whenFalse: HWStack(
  fit: HWStackFit.expand,
  children: [
    HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xFFE5EBED),
        borderRadius: HWBorderRadius.circular(20),
        border: HWBoxBorder(thickness: 2.5, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWSizedBox.expand(),
    ),
    HWDataExists(
      data: HWImageData('mapPreview'),
      whenPresent: HWPadding(
        padding: const HWEdgeInsets.all(3),
        child: HWImage(
          HWImageData('mapPreview'),
          fit: HWImageFit.cover,
          semanticLabel: 'Strasse map preview',
        ),
      ),
      whenAbsent: HWSizedBox.shrink(),
    ),
    HWAlign(
      alignment: HWAlignment.topStart,
      child: HWPadding(
        padding: const HWEdgeInsets.only(left: 9, top: 8),
        child: HWDecoratedBox(
          decoration: HWBoxDecoration(
            color: HWColor.fixed(0xF5FFFFFF),
            borderRadius: HWBorderRadius.circular(10),
            border: HWBoxBorder(thickness: 1, color: HWColor.fixed(0xFF20252A)),
          ),
          child: HWPadding(
            padding: const HWEdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: HWText(
              HWString('locationLabel', defaultValue: 'Ma position'),
              style: HWRoleTextStyle(role: HWTextStyleRole.callout, fontWeight: HWFontWeight.bold),
            ),
          ),
        ),
      ),
    ),
    HWAlign(
      alignment: HWAlignment.topEnd,
      child: HWPadding(
        padding: const HWEdgeInsets.only(right: 9, top: 8),
        child: HWDecoratedBox(
          decoration: HWBoxDecoration(
            color: HWColor.fixed(0xF5FFFFFF),
            borderRadius: HWBorderRadius.circular(10),
            border: HWBoxBorder(thickness: 1, color: HWColor.fixed(0xFF20252A)),
          ),
          child: HWPadding(
            padding: const HWEdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: HWText(
              HWString('locationCity', defaultValue: ''),
              style: HWRoleTextStyle(role: HWTextStyleRole.callout, fontWeight: HWFontWeight.bold),
            ),
          ),
        ),
      ),
    ),
    HWAlign(
      alignment: HWAlignment.bottomCenter,
      child: HWPadding(
        padding: const HWEdgeInsets.only(left: 9, right: 9, bottom: 8),
        child: HWRow(
          crossAxisAlignment: HWCrossAxisAlignment.center,
          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
          spacing: 7,
          children: [
            HWButton(
  'favorites',
  child: HWSizedBox(
    width: 44,
    height: 44,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.star_rounded),
          size: 25,
          color: HWColor.fixed(0xFFF12B43),
          semanticLabel: 'Favorites',
        ),
      ),
    ),
  ),
),
            HWButton(
  'record',
  child: HWSizedBox(
    width: 44,
    height: 44,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.play_arrow_rounded),
          size: 25,
          color: HWColor.fixed(0xFF4055D6),
          semanticLabel: 'Trips',
        ),
      ),
    ),
  ),
),
            HWLink(
  'search',
  url: 'strasse-widget://widget/search',
  child: HWSizedBox(
    width: 132,
    height: 48,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(15),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWPadding(
        padding: const HWEdgeInsets.symmetric(horizontal: 9),
        child: HWRow(
          crossAxisAlignment: HWCrossAxisAlignment.center,
          spacing: 9,
          children: [
            HWIcon(
              HWIconData.fixed(Icons.search_rounded),
              size: 24,
              color: HWColor.fixed(0xFF20A85A),
            ),
            HWText(
              HWString('widgetSearch', defaultValue: 'Search'),
              style: HWRoleTextStyle(
                role: HWTextStyleRole.callout,
                color: HWColor.fixed(0xFF20A85A),
                fontWeight: HWFontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
),
            HWButton(
  'music',
  child: HWSizedBox(
    width: 44,
    height: 44,
    child: HWDecoratedBox(
      decoration: HWBoxDecoration(
        color: HWColor.fixed(0xF9FFFFFF),
        borderRadius: HWBorderRadius.circular(24),
        border: HWBoxBorder(thickness: 2, color: HWColor.fixed(0xFF15191C)),
      ),
      child: HWAlign(
        alignment: HWAlignment.center,
        child: HWIcon(
          HWIconData.fixed(Icons.music_note_rounded),
          size: 25,
          color: HWColor.fixed(0xFFFF7A24),
          semanticLabel: 'Music',
        ),
      ),
    ),
  ),
)
          ],
        ),
      ),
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
      androidSizeRanges: [
        HWAndroidSizeRange(
          maxWidth: 180,
          child: HWBoolConditional(
            data: HWBool('navigationActive', defaultValue: false),
            whenTrue: HWColumn(
              crossAxisAlignment: HWCrossAxisAlignment.start,
              spacing: 3,
              children: [
                HWText(
                  HWString('destination', defaultValue: 'Guidage en cours'),
                  style: HWRoleTextStyle(
                    role: HWTextStyleRole.callout,
                    fontWeight: HWFontWeight.bold,
                  ),
                ),
                HWText(
                  HWString('nextTurn', defaultValue: 'En attente du GPS'),
                  style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                ),
                HWText(
                  HWString('distanceToTurn', defaultValue: '—'),
                  style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                ),
                HWRow(
                  mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                  children: [
                    HWText(HWString('eta', defaultValue: '—')),
                    HWLink(
                      'navigationStop',
                      url: 'strasse-widget://widget/navigation-stop',
                      child: HWText(HWString('widgetStop', defaultValue: 'Arrêter')),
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
                      role: HWTextStyleRole.callout,
                      fontWeight: HWFontWeight.bold,
                    ),
                  ),
                  HWRow(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWText(HWString('recordingDistance', defaultValue: '0,00 km')),
                      HWText(HWString('recordingDuration', defaultValue: '00:00')),
                    ],
                  ),
                  HWRow(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWLink(
                        'recordStopSave',
                        url: 'strasse-widget://widget/record-stop-save',
                        child: HWText(HWString('widgetSave', defaultValue: 'Enregistrer')),
                      ),
                      HWLink(
                        'recordStopDiscard',
                        url: 'strasse-widget://widget/record-stop-discard',
                        child: HWText(HWString('widgetStop', defaultValue: 'Arrêter')),
                      ),
                    ],
                  ),
                ],
              ),
              whenFalse: HWBoolConditional(
                data: HWBool('favoritesVisible', defaultValue: false),
                whenTrue: HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    HWRow(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWText(
                          HWString('widgetFavorites', defaultValue: 'Favoris'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton(
                          'smallHomeFavorites',
                          child: HWText(HWString('widgetHome', defaultValue: '← Accueil')),
                        ),
                      ],
                    ),
                    HWBoolConditional(
                      data: HWBool('favorite0Enabled', defaultValue: false),
                      whenTrue: HWLink(
                        'favorite0',
                        url: 'strasse-widget://widget/favorite?slot=0',
                        data: [
                          HWPayload('name', HWString('favorite0Name', defaultValue: 'Lieu enregistré')),
                          HWPayload('lat', HWDouble('favorite0Lat', defaultValue: 0)),
                          HWPayload('lon', HWDouble('favorite0Lon', defaultValue: 0)),
                          HWPayload('address', HWString('favorite0Address', defaultValue: '')),
                          HWPayload('category', HWString('favorite0Category', defaultValue: '')),
                        ],
                        child: HWText(
                          HWString('favorite0Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ),
                      whenFalse: HWText(HWString('widgetNoResults', defaultValue: 'Aucun résultat')),
                    ),
                    HWBoolConditional(
                      data: HWBool('favorite1Enabled', defaultValue: false),
                      whenTrue: HWLink(
                        'favorite1',
                        url: 'strasse-widget://widget/favorite?slot=1',
                        data: [
                          HWPayload('name', HWString('favorite1Name', defaultValue: 'Lieu enregistré')),
                          HWPayload('lat', HWDouble('favorite1Lat', defaultValue: 0)),
                          HWPayload('lon', HWDouble('favorite1Lon', defaultValue: 0)),
                          HWPayload('address', HWString('favorite1Address', defaultValue: '')),
                          HWPayload('category', HWString('favorite1Category', defaultValue: '')),
                        ],
                        child: HWText(
                          HWString('favorite1Name', defaultValue: 'Lieu enregistré'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ),
                      whenFalse: HWText(HWString.fixed('')),
                    ),
                  ],
                ),
                whenFalse: HWBoolConditional(
                  data: HWBool('musicVisible', defaultValue: false),
                  whenTrue: HWColumn(
                    crossAxisAlignment: HWCrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      HWRow(
                        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                        children: [
                          HWText(
                            HWString('widgetMusic', defaultValue: 'Musique'),
                            style: HWRoleTextStyle(
                              role: HWTextStyleRole.callout,
                              fontWeight: HWFontWeight.bold,
                            ),
                          ),
                          HWButton(
                            'smallHomeMusic',
                            child: HWText(HWString('widgetHome', defaultValue: '← Accueil')),
                          ),
                        ],
                      ),
                      HWText(
                        HWString('musicTrack', defaultValue: 'Aucune lecture en cours'),
                        style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                      ),
                      HWRow(
                        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                        children: [
                          HWLink(
                            'musicPrevious',
                            url: 'strasse-widget://widget/music?source=preferred&action=previous',
                            child: HWText(HWString.fixed('|◀')),
                          ),
                          HWLink(
                            'musicPlay',
                            url: 'strasse-widget://widget/music?source=preferred&action=toggle',
                            child: HWText(HWString('widgetPlayPause', defaultValue: 'Lecture')),
                          ),
                          HWLink(
                            'musicNext',
                            url: 'strasse-widget://widget/music?source=preferred&action=next',
                            child: HWText(HWString.fixed('▶|')),
                          ),
                        ],
                      ),
                      HWRow(
                        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                        children: [
                          HWLink('musicSystem', url: 'strasse-widget://widget/music?source=system', child: HWText(HWString('widgetSystem', defaultValue: 'Système'))),
                          HWLink('musicDeezer', url: 'strasse-widget://widget/music?source=deezer', child: HWText(HWString('widgetDeezer', defaultValue: 'Deezer'))),
                          HWLink('musicLocal', url: 'strasse-widget://widget/music?source=local', child: HWText(HWString('widgetLocalMusic', defaultValue: 'Musique locale'))),
                        ],
                      ),
                    ],
                  ),
                  whenFalse: HWBoolConditional(
                    data: HWBool('recordMenuVisible', defaultValue: false),
                    whenTrue: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        HWRow(
                          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                          children: [
                            HWText(
                              HWString('widgetRoutes', defaultValue: 'Trajets'),
                              style: HWRoleTextStyle(
                                role: HWTextStyleRole.callout,
                                fontWeight: HWFontWeight.bold,
                              ),
                            ),
                            HWButton(
                              'smallHomeRecord',
                              child: HWText(HWString('widgetHome', defaultValue: '← Accueil')),
                            ),
                          ],
                        ),
                        HWRow(
                          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                          children: [
                            HWLink('recordWalk', url: 'strasse-widget://widget/record?activity=walking', child: HWText(HWString('widgetWalking', defaultValue: 'Marche'))),
                            HWLink('recordBike', url: 'strasse-widget://widget/record?activity=cycling', child: HWText(HWString('widgetCycling', defaultValue: 'Vélo'))),
                            HWLink('recordRun', url: 'strasse-widget://widget/record?activity=running', child: HWText(HWString('widgetRunning', defaultValue: 'Démarrer'))),
                          ],
                        ),
                      ],
                    ),
                    whenFalse: HWColumn(
                      crossAxisAlignment: HWCrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        HWColumn(
                          crossAxisAlignment: HWCrossAxisAlignment.start,
                          spacing: 0,
                          children: [
                            HWText(
                              HWString('locationLabel', defaultValue: 'Ma position'),
                              style: HWRoleTextStyle(
                                role: HWTextStyleRole.title,
                                fontWeight: HWFontWeight.bold,
                              ),
                            ),
                            HWText(
                              HWString('locationCity', defaultValue: ''),
                              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                            ),
                          ],
                        ),
                        HWDataExists(
                          data: HWImageData('mapPreview'),
                          whenPresent: HWImage(
                            HWImageData('mapPreview'),
                            width: 160,
                            height: 46,
                            fit: HWImageFit.cover,
                            semanticLabel: 'Carte Strasse autour de votre position',
                          ),
                          whenAbsent: HWColoredBox(
                            color: HWColor.fixed(0xFFE8EEF0),
                            child: HWText(HWString('widgetMap', defaultValue: 'Carte')),
                          ),
                        ),
                        HWText(
                          HWString('nearbySummary', defaultValue: 'Lieux proches'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                        HWRow(
                          spacing: 6,
                          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                          children: [
                            HWButton('compactFavorites', child: HWText(HWString('widgetFavorites', defaultValue: 'Favoris'))),
                            HWButton('compactRecord', child: HWText(HWString('widgetRoutes', defaultValue: 'Trajets'))),
                            HWLink(
                              'compactSearch',
                              url: 'strasse-widget://widget/search?compact=android',
                              child: HWText(HWString('widgetSearch', defaultValue: 'Search')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
  ),
)
class StrasseNavigation {}
