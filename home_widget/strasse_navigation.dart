import 'package:home_widget_generator/home_widget_generator.dart';

/// Widgets natifs Strasse : format compact 2×2 et format paysage 4×2.
@HomeWidget(
  name: 'StrasseNavigationWidget',
  description: 'Carte, position et raccourcis Strasse',
  widgetUrl: 'strasse://widget/search',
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
      children: [
        HWRow(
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
            width: 180,
            height: 104,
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
        HWText(
          HWString('status', defaultValue: 'Prêt à partir'),
          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
        ),
        HWRow(
          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
          children: [
            HWText.fixed('★', style: HWRoleTextStyle(role: HWTextStyleRole.title)),
            HWText.fixed('▶', style: HWRoleTextStyle(role: HWTextStyleRole.title)),
            HWText.fixed('⌕', style: HWRoleTextStyle(role: HWTextStyleRole.title)),
          ],
        ),
      ],
    ),
    medium: HWColumn(
      children: [
        HWRow(
          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
          children: [
            HWText(
              HWString('locationLabel', defaultValue: 'Ma position'),
              style: HWRoleTextStyle(
                role: HWTextStyleRole.title,
                fontWeight: HWFontWeight.bold,
              ),
            ),
            HWText(
              HWString('status', defaultValue: 'Prêt à partir'),
              style: HWRoleTextStyle(role: HWTextStyleRole.caption),
            ),
          ],
        ),
        HWRow(
          children: [
            HWDataExists(
              data: HWImageData('mapPreview'),
              whenPresent: HWImage(
                HWImageData('mapPreview'),
                width: 190,
                height: 112,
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
            HWColumn(
              children: [
                HWText(
                  HWString('destination', defaultValue: 'Où souhaitez-vous aller ?'),
                  style: HWRoleTextStyle(
                    role: HWTextStyleRole.headline,
                    fontWeight: HWFontWeight.bold,
                  ),
                ),
                HWText(
                  HWString('nextTurn', defaultValue: 'Aucun guidage actif'),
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
                  style: HWRoleTextStyle(
                    role: HWTextStyleRole.callout,
                    fontWeight: HWFontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        HWRow(
          mainAxisAlignment: HWMainAxisAlignment.spaceBetween,
          children: [
            HWText.fixed('★  Favoris', style: HWRoleTextStyle(role: HWTextStyleRole.callout)),
            HWText.fixed('▶  Parcours', style: HWRoleTextStyle(role: HWTextStyleRole.callout)),
            HWText.fixed('⌕  Rechercher', style: HWRoleTextStyle(role: HWTextStyleRole.callout)),
            HWText.fixed('♫  Musique', style: HWRoleTextStyle(role: HWTextStyleRole.callout)),
          ],
        ),
        HWText(
          HWString('mapAttribution', defaultValue: '© OpenStreetMap contributors'),
          style: HWRoleTextStyle(role: HWTextStyleRole.caption),
        ),
      ],
    ),
  ),
)
class StrasseNavigation {}
