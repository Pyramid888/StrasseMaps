#!/usr/bin/env python3
"""Applique la configuration Strasse aux projets Android et iOS générés par `flutter create`.

Idempotent : peut être relancé sans dupliquer les modifications.
Chaque modification qui ne trouve pas son motif affiche un AVERTISSEMENT avec la marche à suivre manuelle
(les gabarits de Flutter évoluent d'une version à l'autre).
"""
import glob
import os
import plistlib
import re
import shutil
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
os.chdir(ROOT)
WARNINGS = []


def warn(msg):
    WARNINGS.append(msg)
    print("AVERTISSEMENT :", msg)


def read(path):
    with open(path, "r", encoding="utf-8") as f:
        return f.read()


def write(path, content):
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)


def copy_tree(src, dst):
    for base, _dirs, files in os.walk(src):
        rel = os.path.relpath(base, src)
        target = os.path.join(dst, rel) if rel != "." else dst
        os.makedirs(target, exist_ok=True)
        for name in files:
            shutil.copy2(os.path.join(base, name), os.path.join(target, name))


# ---------------------------------------------------------------- Ressources (icônes, démarrage)
def patch_resources():
    res = "android/app/src/main/res"
    if os.path.isdir("android"):
        copy_tree("platform_assets/android_res", res)
        print("Icônes et écran de démarrage Android copiés.")
    xc = "ios/Runner/Assets.xcassets"
    if os.path.isdir(xc):
        subs = sorted(d for d in os.listdir("platform_assets/ios_assets") if d.endswith((".appiconset", ".imageset")))
        for sub in subs:
            target = os.path.join(xc, sub)
            os.makedirs(target, exist_ok=True)
            copy_tree(os.path.join("platform_assets/ios_assets", sub), target)
        print(f"Icônes iOS ({len(subs)} jeux, dont les icônes alternatives) et image de démarrage copiées.")


# ---------------------------------------------------------------- Code natif et icônes alternatives
def patch_native_android():
    """Manifeste complet (alias d'icônes, audio, retour d'authentification) et MainActivity.kt."""
    manifest = "android/app/src/main/AndroidManifest.xml"
    template = "platform_assets/native/AndroidManifest.xml"
    if os.path.exists(manifest) and os.path.exists(template) and "ALIAS_ICONES_DEBUT" not in read(manifest):
        shutil.copy2(template, manifest)
        print("AndroidManifest.xml remplacé par le modèle Strasse (alias d'icônes, audio, authentification).")
    if os.path.exists(manifest):
        manifest_content = read(manifest)
        if 'android:name=".WidgetLaunchActivity"' not in manifest_content:
            launcher_anchor = '        <activity\n            android:name=".MainActivity"'
            widget_bridge = (
                '        <activity\n'
                '            android:name=".WidgetLaunchActivity"\n'
                '            android:exported="false"\n'
                '            android:excludeFromRecents="true"\n'
                '            android:noHistory="true"\n'
                '            android:launchMode="singleTop"\n'
                '            android:theme="@android:style/Theme.Translucent.NoTitleBar">\n'
                '            <intent-filter>\n'
                '                <action android:name="android.intent.action.MAIN"/>\n'
                '                <category android:name="android.intent.category.LAUNCHER"/>\n'
                '            </intent-filter>\n'
                '        </activity>\n'
            )
            if launcher_anchor in manifest_content:
                manifest_content = manifest_content.replace(launcher_anchor, widget_bridge + launcher_anchor, 1)
                write(manifest, manifest_content)
                print("AndroidManifest.xml : activité relais privée du widget ajoutée.")
            else:
                warn("Activité MainActivity introuvable : relais du widget Android non déclaré.")
    kt = glob.glob("android/app/src/main/kotlin/**/MainActivity.kt", recursive=True)
    src = "platform_assets/native/MainActivity.kt"
    if not kt or not os.path.exists(src):
        return warn("MainActivity.kt introuvable : copier platform_assets/native/MainActivity.kt à la main.")
    pkg = re.search(r"^package\s+([\w.]+)", read(kt[0]), re.M)
    code = read(src)
    if pkg:
        code = re.sub(r"^package\s+[\w.]+", "package " + pkg.group(1), code, count=1, flags=re.M)
    write(kt[0], code)
    print("MainActivity.kt copié (changement d'icône, musique locale).")

    bridge_src = "platform_assets/native/WidgetLaunchActivity.kt"
    if os.path.exists(bridge_src):
        bridge_code = read(bridge_src)
        if pkg:
            bridge_code = re.sub(
                r"^package\s+[\w.]+",
                "package " + pkg.group(1),
                bridge_code,
                count=1,
                flags=re.M,
            )
        bridge_dst = os.path.join(os.path.dirname(kt[0]), "WidgetLaunchActivity.kt")
        write(bridge_dst, bridge_code)
        print("WidgetLaunchActivity.kt copié (relais privé des lancements du widget).")
    else:
        warn("WidgetLaunchActivity.kt introuvable : les taps globaux du widget Android ne seront pas relayés.")


def patch_native_ios():
    """AppDelegate.swift et déclaration idempotente des icônes alternatives dans Xcode."""
    src = "platform_assets/native/AppDelegate.swift"
    if os.path.isdir("ios/Runner") and os.path.exists(src):
        native_delegate = read(src)
        required_handlers = ('case "status":', 'case "metadataForFile":')
        missing_handlers = [handler for handler in required_handlers if handler not in native_delegate]
        if missing_handlers:
            raise RuntimeError(
                "Le modèle platform_assets/native/AppDelegate.swift est incomplet : "
                + ", ".join(missing_handlers)
                + ". Refus de l'appliquer pour ne pas supprimer la restauration MusicKit "
                "ou les métadonnées de musique locale."
            )
        shutil.copy2(src, "ios/Runner/AppDelegate.swift")
        print("AppDelegate.swift copié (icônes, restauration MusicKit et métadonnées audio).")

    pbx = "ios/Runner.xcodeproj/project.pbxproj"
    if not os.path.exists(pbx):
        return warn("ios/Runner.xcodeproj/project.pbxproj introuvable : lancer `flutter create --platforms=ios .` (tool/ci_prepare.sh le fait), puis ce script.")

    names = sorted(
        d[:-len(".appiconset")]
        for d in os.listdir("platform_assets/ios_assets")
        if d.startswith("AppIcon-") and d.endswith(".appiconset")
    )
    if not names:
        return warn("Aucun jeu d'icône alternative .appiconset trouvé dans platform_assets/ios_assets.")

    s = read(pbx)
    alternate_value = '"%s"' % " ".join(names)
    alternate_pattern = re.compile(
        r"^(?P<indent>[ \t]*)ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES\s*=\s*[^;]*;",
        re.M,
    )
    if alternate_pattern.search(s):
        s = alternate_pattern.sub(
            lambda m: f"{m.group('indent')}ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = {alternate_value};",
            s,
        )
    else:
        anchor_pattern = re.compile(
            r"^(?P<indent>[ \t]*)ASSETCATALOG_COMPILER_APPICON_NAME\s*=\s*AppIcon;",
            re.M,
        )
        s, count = anchor_pattern.subn(
            lambda m: (
                m.group(0)
                + "\n"
                + m.group("indent")
                + f"ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = {alternate_value};"
            ),
            s,
        )
        if count == 0:
            return warn("ASSETCATALOG_COMPILER_APPICON_NAME introuvable dans project.pbxproj : icônes alternatives non déclarées.")

    # Apple/Xcode n'inclut pas nécessairement les jeux alternatifs dans le bundle sans ce réglage.
    # L'appliquer à chaque configuration et le réparer même si la liste des icônes était déjà présente.
    lines = s.splitlines(keepends=True)
    normalized = []
    for index, line in enumerate(lines):
        normalized.append(line)
        match = re.match(
            r"^(?P<indent>[ \t]*)ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES\s*=\s*[^;]*;",
            line,
        )
        if match:
            following = lines[index + 1] if index + 1 < len(lines) else ""
            if not re.match(
                r"^[ \t]*ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS\s*=",
                following,
            ):
                newline = "\r\n" if line.endswith("\r\n") else "\n"
                normalized.append(
                    f"{match.group('indent')}ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;{newline}"
                )

    s = "".join(normalized)
    write(pbx, s)
    print(f"project.pbxproj : {len(names)} icônes alternatives déclarées et incluses dans le bundle Xcode.")


# ---------------------------------------------------------------- Android
ANDROID_PERMISSIONS = [
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION",
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_LOCATION",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.WAKE_LOCK",
]


def patch_manifest():
    path = "android/app/src/main/AndroidManifest.xml"
    if not os.path.exists(path):
        return warn("AndroidManifest.xml introuvable.")
    s = read(path)
    if "FOREGROUND_SERVICE_LOCATION" not in s:
        lines = "".join(f'    <uses-permission android:name="{p}"/>\n' for p in ANDROID_PERMISSIONS)
        lines += '    <uses-feature android:name="android.hardware.location.gps" android:required="false"/>\n'
        s = re.sub(r"(<manifest[^>]*>\s*\n)", lambda m: m.group(1) + lines, s, count=1)
    s = re.sub(r'android:label="[^"]*"', 'android:label="Strasse"', s, count=1)
    if "android:icon=" not in s:
        s = s.replace("<application", '<application\n        android:icon="@mipmap/ic_launcher"', 1)
    if "android:roundIcon=" not in s:
        s = s.replace("<application", '<application\n        android:roundIcon="@mipmap/ic_launcher_round"', 1)
    if "usesCleartextTraffic" not in s:
        s = s.replace("<application", '<application\n        android:usesCleartextTraffic="false"', 1)
    if 'android:scheme="strasse-widget"' not in s:
        main_activity = s.find('android:name=".MainActivity"')
        if main_activity >= 0:
            activity_end = s.find("</activity>", main_activity)
            if activity_end >= 0:
                widget_filter = (
                    '            <intent-filter>\n'
                    '                <action android:name="android.intent.action.VIEW"/>\n'
                    '                <category android:name="android.intent.category.DEFAULT"/>\n'
                    '                <category android:name="android.intent.category.BROWSABLE"/>\n'
                    '                <data android:scheme="strasse-widget" android:host="widget"/>\n'
                    '            </intent-filter>\n'
                )
                s = s[:activity_end] + widget_filter + s[activity_end:]
    write(path, s)
    print("AndroidManifest.xml configuré (permissions, nom, icônes, HTTPS obligatoire).")


def patch_gradle():
    """Copie les fichiers Gradle de référence de Strasse (AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.10, compileSdk 36, Java 17).

    Ils remplacent entièrement ceux du gabarit de `flutter create` : leur structure change d'une version de Flutter à l'autre,
    et une modification par expressions régulières casserait à la première évolution. `local.properties` n'est jamais touché.
    """
    src = "platform_assets/android_gradle"
    if not os.path.isdir(src) or not os.path.isdir("android"):
        return warn("platform_assets/android_gradle ou android/ introuvable : configuration Gradle non appliquée.")
    mapping = {
        "settings.gradle.kts": "android/settings.gradle.kts",
        "build.gradle.kts": "android/build.gradle.kts",
        "app.build.gradle.kts": "android/app/build.gradle.kts",
        "gradle.properties": "android/gradle.properties",
        "gradle-wrapper.properties": "android/gradle/wrapper/gradle-wrapper.properties",
    }
    for name, dst in mapping.items():
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(src, name), dst)
    # Les anciens fichiers Groovy du gabarit ne doivent pas coexister avec les .kts.
    for old in ("android/build.gradle", "android/settings.gradle", "android/app/build.gradle"):
        if os.path.exists(old):
            os.remove(old)
    print("Fichiers Gradle de référence copiés (AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.10, compileSdk 36, Java 17).")


# ---------------------------------------------------------------- iOS
LOCATION_TEXT = (
    "Strasse utilise votre position pour afficher votre emplacement sur la carte, calculer des itinéraires "
    "et vous guider, y compris lorsque l'écran est verrouillé pendant une navigation. "
    "Votre position n'est jamais vendue ni envoyée à un serveur publicitaire."
)


def plist_set(s, key, value_xml):
    """Ajoute ou remplace une clé de premier niveau dans un Info.plist."""
    pattern = re.compile(r"<key>%s</key>\s*(<string>.*?</string>|<true/>|<false/>|<array>.*?</array>)" % re.escape(key), re.S)
    entry = f"<key>{key}</key>\n\t{value_xml}"
    if pattern.search(s):
        return pattern.sub(lambda _m: entry, s, count=1)
    return re.sub(r"</dict>\s*</plist>", lambda _m: f"\t{entry}\n</dict>\n</plist>", s, count=1)


def patch_info_plist():
    path = "ios/Runner/Info.plist"
    if not os.path.exists(path):
        return warn("Info.plist introuvable.")
    s = read(path)
    s = plist_set(s, "CFBundleDisplayName", "<string>Strasse</string>")
    s = plist_set(s, "CFBundleName", "<string>Strasse</string>")
    s = plist_set(s, "NSLocationWhenInUseUsageDescription", f"<string>{LOCATION_TEXT}</string>")
    s = plist_set(
        s,
        "UIBackgroundModes",
        "<array>\n\t\t<string>location</string>\n\t\t<string>audio</string>\n\t</array>",
    )
    s = plist_set(s, "ITSAppUsesNonExemptEncryption", "<false/>")
    s = plist_set(
        s,
        "NSAppleMusicUsageDescription",
        "<string>Strasse accède à votre bibliothèque Apple Music uniquement pour lire votre musique pendant le trajet. Rien n'est envoyé ailleurs.</string>",
    )
    s = plist_set(s, "LSApplicationQueriesSchemes", "<array>\n\t\t<string>spotify</string>\n\t\t<string>music</string>\n\t\t<string>deezer</string>\n\t</array>")
    plist_data = plistlib.loads(s.encode("utf-8"))
    url_types = plist_data.get("CFBundleURLTypes", [])
    if not isinstance(url_types, list):
        url_types = []
    existing_schemes = {
        scheme
        for entry in url_types
        if isinstance(entry, dict)
        for scheme in entry.get("CFBundleURLSchemes", [])
        if isinstance(scheme, str)
    }
    for scheme in ("strasse", "strasse-widget"):
        if scheme not in existing_schemes:
            url_types.append({
                "CFBundleTypeRole": "Editor",
                "CFBundleURLSchemes": [scheme],
            })
    plist_data["CFBundleURLTypes"] = url_types
    s = plistlib.dumps(plist_data, fmt=plistlib.FMT_XML, sort_keys=False).decode("utf-8")
    # Cycle de vie UIScene (Flutter 3.38+) : indispensable à l'enregistrement des canaux natifs (voir AppDelegate.swift).
    if "UIApplicationSceneManifest" not in s and "_UIApplicationSceneManifest" not in s:
        scene = (
            "<dict>\n\t\t<key>UIApplicationSupportsMultipleScenes</key>\n\t\t<false/>\n\t\t<key>UISceneConfigurations</key>\n\t\t<dict>\n"
            "\t\t\t<key>UIWindowSceneSessionRoleApplication</key>\n\t\t\t<array>\n\t\t\t\t<dict>\n"
            "\t\t\t\t\t<key>UISceneClassName</key>\n\t\t\t\t\t<string>UIWindowScene</string>\n"
            "\t\t\t\t\t<key>UISceneDelegateClassName</key>\n\t\t\t\t\t<string>FlutterSceneDelegate</string>\n"
            "\t\t\t\t\t<key>UISceneConfigurationName</key>\n\t\t\t\t\t<string>flutter</string>\n"
            "\t\t\t\t\t<key>UISceneStoryboardFile</key>\n\t\t\t\t\t<string>Main</string>\n"
            "\t\t\t\t</dict>\n\t\t\t</array>\n\t\t</dict>\n\t</dict>"
        )
        s = plist_set(s, "UIApplicationSceneManifest", scene)
    write(path, s)
    print("Info.plist configuré (permissions, retours OAuth Strasse, arrière-plan et icônes).")


def _pbx_matching_brace(content, open_index):
    """Return the matching closing brace, skipping PBX comments and strings."""
    depth = 0
    in_string = False
    escaped = False
    in_line_comment = False
    in_block_comment = False
    index = open_index

    while index < len(content):
        char = content[index]
        next_char = content[index + 1] if index + 1 < len(content) else ""

        if in_line_comment:
            if char == "\\n":
                in_line_comment = False
            index += 1
            continue

        if in_block_comment:
            if char == "*" and next_char == "/":
                in_block_comment = False
                index += 2
            else:
                index += 1
            continue

        if in_string:
            if escaped:
                escaped = False
            elif char == "\\\\":
                escaped = True
            elif char == '"':
                in_string = False
            index += 1
            continue

        if char == "/" and next_char == "/":
            in_line_comment = True
            index += 2
            continue
        if char == "/" and next_char == "*":
            in_block_comment = True
            index += 2
            continue
        if char == '"':
            in_string = True
        elif char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return index
        index += 1

    raise ValueError("Accolade fermante introuvable dans project.pbxproj.")


def _pbx_object_bounds(content, object_id):
    """Find one PBX object by its 24-character identifier."""
    pattern = re.compile(
        rf"(?m)^[ \\t]*{re.escape(object_id)}(?:[ \\t]*/\\*.*?\\*/)?[ \\t]*=[ \\t]*\\{{"
    )
    match = pattern.search(content)
    if match is None:
        return None
    open_index = content.find("{", match.start(), match.end())
    close_index = _pbx_matching_brace(content, open_index)
    return match.start(), open_index, close_index + 1


def patch_widget_extension_deployment_target():
    """Set only the interactive WidgetKit extension target to iOS 17.

    AppIntents used by native interactive widget buttons require iOS 17. The
    Runner app and Flutter framework remain at the app's iOS 15 minimum.
    """
    pbx = "ios/Runner.xcodeproj/project.pbxproj"
    if not os.path.isfile(pbx):
        return warn("project.pbxproj introuvable : cible iOS 17 de l'extension widget non appliquée.")

    content = read(pbx)
    target_name = "StrasseNavigationHomeWidget"
    list_pattern = re.compile(
        rf'(?ms)^[ \\t]*(?P<list_id>[A-F0-9]{{24}})[ \\t]*/\\* '
        rf'Build configuration list for PBXNativeTarget "{re.escape(target_name)}" '
        rf'\\*/[ \\t]*=[ \\t]*\\{{'
        rf'(?P<body>.*?)^[ \\t]*\\}};'
    )
    list_match = list_pattern.search(content)
    if list_match is None:
        return warn(
            f"Cible Xcode {target_name} introuvable : cible iOS 17 de l'extension non appliquée."
        )

    config_array = re.search(
        r"buildConfigurations\\s*=\\s*\\((?P<items>.*?)\\);",
        list_match.group("body"),
        re.S,
    )
    if config_array is None:
        return warn(
            f"Configurations Debug/Release/Profile introuvables pour {target_name}."
        )

    config_ids = re.findall(r"(?m)([A-F0-9]{24})[ \\t]*/\\*", config_array.group("items"))
    if not config_ids:
        return warn(f"Aucune configuration Xcode trouvée pour {target_name}.")

    updated = content
    changed = 0
    for config_id in config_ids:
        bounds = _pbx_object_bounds(updated, config_id)
        if bounds is None:
            return warn(
                f"Configuration Xcode {config_id} introuvable pour {target_name}."
            )
        object_start, object_open, object_end = bounds
        object_text = updated[object_start:object_end]
        if not re.search(r"\\bisa\\s*=\\s*XCBuildConfiguration\\s*;", object_text):
            return warn(
                f"Objet Xcode {config_id} n'est pas une XCBuildConfiguration."
            )

        settings_match = re.search(r"buildSettings\\s*=\\s*\\{", object_text)
        if settings_match is None:
            return warn(
                f"buildSettings introuvable dans la configuration {config_id} de {target_name}."
            )
        settings_open = object_start + settings_match.end() - 1
        settings_close = _pbx_matching_brace(updated, settings_open)
        settings_text = updated[settings_open + 1:settings_close]
        setting_pattern = re.compile(
            r"(?m)^(?P<indent>[ \\t]*)IPHONEOS_DEPLOYMENT_TARGET\\s*=\\s*[^;]+;"
        )
        setting_matches = list(setting_pattern.finditer(settings_text))
        if setting_matches:
            first = setting_matches[0]
            replacement = f"{first.group('indent')}IPHONEOS_DEPLOYMENT_TARGET = 17.0;"
            new_settings = setting_text[:first.start()] + replacement + setting_text[first.end():]
            for duplicate in reversed(setting_matches[1:]):
                new_settings = new_settings[:duplicate.start()] + new_settings[duplicate.end():]
        else:
            newline = "\\r\\n" if "\\r\\n" in updated else "\\n"
            indent_match = re.search(r"(?m)^([ \\t]*)\\S", settings_text)
            indent = indent_match.group(1) if indent_match else "\\t\\t\\t\\t"
            suffix = "" if settings_text.endswith(newline) else newline
            new_settings = settings_text + suffix + f"{indent}IPHONEOS_DEPLOYMENT_TARGET = 17.0;" + newline

        if new_settings != settings_text:
            updated = updated[:settings_open + 1] + new_settings + updated[settings_close:]
            changed += 1

    if changed:
        write(pbx, updated)
    print(
        f"{target_name} : cible iOS 17.0 appliquée à "
        f"{len(config_ids)} configuration(s) ; Runner reste à iOS 15.0."
    )


def patch_podfile():
    path = "ios/Podfile"
    if not os.path.exists(path):
        return warn("Podfile introuvable.")
    s = read(path)
    s2, n = re.subn(r"^\s*#?\s*platform :ios, '[^']*'", "platform :ios, '15.0'", s, count=1, flags=re.M)
    if n == 0:
        s2 = "platform :ios, '15.0'\n" + s
    write(path, s2)

    # Xcode 27 exige iOS 15 : garder le Podfile, Runner et Flutter.framework alignés.
    pbx = "ios/Runner.xcodeproj/project.pbxproj"
    if os.path.exists(pbx):
        project = read(pbx)
        project, count = re.subn(
            r"IPHONEOS_DEPLOYMENT_TARGET = [^;]+;",
            "IPHONEOS_DEPLOYMENT_TARGET = 15.0;",
            project,
        )
        if count:
            write(pbx, project)
            print(f"project.pbxproj : cible iOS 15.0 appliquée ({count} réglages).")
        else:
            warn("IPHONEOS_DEPLOYMENT_TARGET introuvable dans project.pbxproj : définir manuellement la cible iOS 15.0.")
    else:
        warn("project.pbxproj absent : la cible iOS 15.0 devra être vérifiée après génération du projet Xcode.")

    framework = "ios/Flutter/AppFrameworkInfo.plist"
    if os.path.exists(framework):
        info = read(framework)
        info, count = re.subn(
            r"(<key>MinimumOSVersion</key>\s*<string>)[^<]+(</string>)",
            r"\g<1>15.0\g<2>",
            info,
            count=1,
        )
        if count:
            write(framework, info)
        else:
            warn("MinimumOSVersion introuvable dans AppFrameworkInfo.plist : vérifier manuellement la cible iOS 15.0.")
    else:
        warn("AppFrameworkInfo.plist introuvable : vérifier manuellement la cible iOS 15.0.")

    print("Cible iOS 15.0 appliquée au Podfile et aux réglages natifs.")


# ---------------------------------------------------------------- Divers
def remove_default_test():
    path = "test/widget_test.dart"
    if os.path.exists(path) and "MyApp" in read(path):
        os.remove(path)
        print("Test par défaut de flutter create supprimé.")


def generate_home_widgets():
    """Génère les extensions WidgetKit et Android Glance depuis home_widget/*.dart."""
    ios_project = "ios/Runner.xcodeproj/project.pbxproj"
    if not os.path.isdir("android") or not os.path.isfile(ios_project):
        return warn("Widgets natifs non générés : lancer `bash tool/ci_prepare.sh all` pour créer Android + Xcode et générer les deux extensions.")
    print("Génération des widgets natifs WidgetKit / Android Glance…")
    subprocess.run(["dart", "run", "home_widget_cli:home_widget", "generate"], cwd=ROOT, check=True)
    patch_widget_extension_deployment_target()


if __name__ == "__main__":
    patch_resources()
    if os.path.isdir("android"):
        patch_native_android()
        patch_manifest()
        patch_gradle()
    if os.path.isdir("ios"):
        patch_native_ios()
        patch_info_plist()
        patch_podfile()
    remove_default_test()
    generate_home_widgets()
    if WARNINGS:
        print(f"\n{len(WARNINGS)} avertissement(s) : voir INSTALLATION.md pour les étapes manuelles.")
        sys.exit(0)
    print("\nConfiguration des plateformes terminée.")
