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
    maxResizeWidth: 250,
    maxResizeHeight: 110,
    targetCellWidth: 2,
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
        HWText(
          HWString('locationLabel', defaultValue: 'Ma position'),
          style: HWRoleTextStyle(
            role: HWTextStyleRole.title,
            fontWeight: HWFontWeight.bold,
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
              HWText(HWString.fixed('Touchez le widget pour afficher le guidage')),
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
                HWText(HWString.fixed('Touchez le widget pour gérer le parcours')),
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
                        HWString.fixed('Favoris'),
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
                    whenFalse: HWText(HWString.fixed('Aucun autre favori')),
                  ),
                  HWText(HWString.fixed('Touchez le widget pour choisir un favori')),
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
                          HWString.fixed('Musique'),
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
                    HWText(HWString.fixed('Touchez le widget pour ouvrir le lecteur')),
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
                            HWString.fixed('Parcours'),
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
                      HWText(HWString.fixed('Marche · Vélo · Course')),
                      HWText(HWString.fixed('Touchez le widget pour démarrer')),
                    ],
                  ),
                  whenFalse: HWColumn(
                    crossAxisAlignment: HWCrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      HWColumn(
                        crossAxisAlignment: HWCrossAxisAlignment.start,
                        spacing: 0,
                        children: [
                          HWText(
                            HWString('locationLabel', defaultValue: 'Ma position'),
                            style: HWRoleTextStyle(
                              role: HWTextStyleRole.headline,
                              fontWeight: HWFontWeight.bold,
                            ),
                          ),
                          HWText(
                            HWString('locationCity', defaultValue: ' '),
                            style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                          ),
                        ],
                      ),
                      HWDataExists(
                        data: HWImageData('mapPreview'),
                        whenPresent: HWImage(
                          HWImageData('mapPreview'),
                          width: 140,
                          height: 58,
                          fit: HWImageFit.cover,
                          semanticLabel: 'Carte Strasse autour de votre position',
                        ),
                        whenAbsent: HWColoredBox(
                          color: HWColor.fixed(0xFFE8EEF0),
                          child: HWText(
                            HWString.fixed('Carte en attente de position'),
                            style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                          ),
                        ),
                      ),
                      HWText(
                        HWString('nearbySummary', defaultValue: 'Lieux proches'),
                        style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                      ),
                      HWRow(
                        mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                        spacing: 4,
                        children: [
                          HWButton(
                            'smallFavorites',
                            child: HWColumn(
                              spacing: 1,
                              children: [
                                HWText(HWString.fixed('★')),
                                HWText(HWString.fixed('Favoris'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                              ],
                            ),
                          ),
                          HWButton(
                            'smallRecord',
                            child: HWColumn(
                              spacing: 1,
                              children: [
                                HWText(HWString.fixed('●')),
                                HWText(HWString.fixed('Parcours'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                              ],
                            ),
                          ),
                          HWLink(
                            'smallSearch',
                            url: 'strasse-widget://widget/search?compact=ios',
                            child: HWColumn(
                              spacing: 1,
                              children: [
                                HWText(HWString.fixed('⌕')),
                                HWText(HWString.fixed('Rechercher'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                              ],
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
        ),
      ],
    ),
    medium: HWColumn(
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
          HWText(HWString.fixed(
            'STRASSE'),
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
          child: HWText(HWString.fixed(
            'Carte en attente de position'),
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
                HWString.fixed('Arrêter'),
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
                    child: HWText(HWString.fixed(
                      'Arrêter et enregistrer'),
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.callout,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                  ),
                  HWLink(
                    'recordStopDiscard',
                    url: 'strasse-widget://widget/record-stop-discard',
                    child: HWText(HWString.fixed(
                      'Abandonner'),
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
                    HWText(HWString.fixed(
                      'Favoris enregistrés'),
                      style: HWRoleTextStyle(
                        role: HWTextStyleRole.headline,
                        fontWeight: HWFontWeight.bold,
                      ),
                    ),
                    HWButton(
                      'homeFavorites',
                      child: HWText(HWString.fixed('← Accueil')),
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
                      HWText(HWString.fixed(
                        'Musique'),
                        style: HWRoleTextStyle(
                          role: HWTextStyleRole.headline,
                          fontWeight: HWFontWeight.bold,
                        ),
                      ),
                      HWButton('homeMusic', child: HWText(HWString.fixed('← Accueil'))),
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
                        child: HWText(HWString.fixed('|◀ Précédent')),
                      ),
                      HWLink(
                        'musicPlay',
                        url: 'strasse-widget://widget/music?source=preferred&action=toggle',
                        child: HWText(HWString.fixed('Lecture / Pause')),
                      ),
                      HWLink(
                        'musicNext',
                        url: 'strasse-widget://widget/music?source=preferred&action=next',
                        child: HWText(HWString.fixed('Suivant ▶|')),
                      ),
                    ],
                  ),
                  HWColumn(
                    mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                    children: [
                      HWLink('musicSystem', url: 'strasse-widget://widget/music?source=system', child: HWText(HWString.fixed('En cours'))),
                      HWLink('musicDeezer', url: 'strasse-widget://widget/music?source=deezer', child: HWText(HWString.fixed('Deezer'))),
                      HWLink('musicLocal', url: 'strasse-widget://widget/music?source=local', child: HWText(HWString.fixed('Locaux'))),
                      HWLink('musicCustom', url: 'strasse-widget://widget/music?source=custom', child: HWText(HWString.fixed('Personnalisé'))),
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
                        HWText(HWString.fixed(
                          'Enregistrer un trajet'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.headline,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton('homeRecord', child: HWText(HWString.fixed('← Accueil'))),
                      ],
                    ),
                    HWColumn(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      children: [
                        HWLink('recordWalk', url: 'strasse-widget://widget/record?activity=walking', child: HWText(HWString.fixed('Marche'))),
                        HWLink('recordBike', url: 'strasse-widget://widget/record?activity=cycling', child: HWText(HWString.fixed('Vélo'))),
                        HWLink('recordRun', url: 'strasse-widget://widget/record?activity=running', child: HWText(HWString.fixed('Course'))),
                      ],
                    ),
                  ],
                ),
                whenFalse: HWColumn(
                  crossAxisAlignment: HWCrossAxisAlignment.start,
                  spacing: 5,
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
                                role: HWTextStyleRole.headline,
                                fontWeight: HWFontWeight.bold,
                              ),
                            ),
                            HWText(
                              HWString('locationCity', defaultValue: ' '),
                              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                            ),
                          ],
                        ),
                        HWText(
                          HWString('status', defaultValue: 'Prêt à partir'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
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
                        color: HWColor.fixed(0xFFE8EEF0),
                        child: HWText(HWString.fixed('Carte en attente de position')),
                      ),
                    ),
                    HWRow(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      spacing: 10,
                      children: [
                        HWText(
                          HWString('nearbySummary', defaultValue: 'Lieux proches'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                        HWText(
                          HWString('musicTrack', defaultValue: 'Aucune lecture en cours'),
                          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
                        ),
                      ],
                    ),
                    HWRow(
                      mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                      spacing: 6,
                      children: [
                        HWButton(
                          'favorites',
                          child: HWColumn(
                            spacing: 1,
                            children: [
                              HWText(HWString.fixed('★')),
                              HWText(HWString.fixed('Favoris'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                            ],
                          ),
                        ),
                        HWButton(
                          'record',
                          child: HWColumn(
                            spacing: 1,
                            children: [
                              HWText(HWString.fixed('●')),
                              HWText(HWString.fixed('Parcours'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                            ],
                          ),
                        ),
                        HWLink(
                          'search',
                          url: 'strasse-widget://widget/search',
                          child: HWColumn(
                            spacing: 1,
                            children: [
                              HWText(HWString.fixed('⌕')),
                              HWText(HWString.fixed('Rechercher'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                            ],
                          ),
                        ),
                        HWButton(
                          'music',
                          child: HWColumn(
                            spacing: 1,
                            children: [
                              HWText(HWString.fixed('♫')),
                              HWText(HWString.fixed('Musique'), style: HWRoleTextStyle(role: HWTextStyleRole.caption)),
                            ],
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
                      child: HWText(HWString.fixed('Arrêter')),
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
                        child: HWText(HWString.fixed('Enregistrer')),
                      ),
                      HWLink(
                        'recordStopDiscard',
                        url: 'strasse-widget://widget/record-stop-discard',
                        child: HWText(HWString.fixed('Arrêter')),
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
                          HWString.fixed('Favoris'),
                          style: HWRoleTextStyle(
                            role: HWTextStyleRole.callout,
                            fontWeight: HWFontWeight.bold,
                          ),
                        ),
                        HWButton(
                          'smallHomeFavorites',
                          child: HWText(HWString.fixed('Accueil')),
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
                      whenFalse: HWText(HWString.fixed('Aucun favori enregistré')),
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
                            HWString.fixed('Musique'),
                            style: HWRoleTextStyle(
                              role: HWTextStyleRole.callout,
                              fontWeight: HWFontWeight.bold,
                            ),
                          ),
                          HWButton(
                            'smallHomeMusic',
                            child: HWText(HWString.fixed('Accueil')),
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
                            child: HWText(HWString.fixed('Lecture / Pause')),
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
                          HWLink('musicSystem', url: 'strasse-widget://widget/music?source=system', child: HWText(HWString.fixed('Système'))),
                          HWLink('musicDeezer', url: 'strasse-widget://widget/music?source=deezer', child: HWText(HWString.fixed('Deezer'))),
                          HWLink('musicLocal', url: 'strasse-widget://widget/music?source=local', child: HWText(HWString.fixed('Local'))),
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
                              HWString.fixed('Nouveau parcours'),
                              style: HWRoleTextStyle(
                                role: HWTextStyleRole.callout,
                                fontWeight: HWFontWeight.bold,
                              ),
                            ),
                            HWButton(
                              'smallHomeRecord',
                              child: HWText(HWString.fixed('Accueil')),
                            ),
                          ],
                        ),
                        HWRow(
                          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
                          children: [
                            HWLink('recordWalk', url: 'strasse-widget://widget/record?activity=walking', child: HWText(HWString.fixed('Marche'))),
                            HWLink('recordBike', url: 'strasse-widget://widget/record?activity=cycling', child: HWText(HWString.fixed('Vélo'))),
                            HWLink('recordRun', url: 'strasse-widget://widget/record?activity=running', child: HWText(HWString.fixed('Course'))),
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
                              HWString('locationCity', defaultValue: ' '),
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
                            child: HWText(HWString.fixed('Carte en attente de position')),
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
                            HWButton('compactFavorites', child: HWText(HWString.fixed('★ Favoris'))),
                            HWButton('compactRecord', child: HWText(HWString.fixed('● Parcours'))),
                            HWLink(
                              'compactSearch',
                              url: 'strasse-widget://widget/search?compact=android',
                              child: HWText(HWString.fixed('⌕ Rechercher')),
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
