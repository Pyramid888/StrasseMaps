import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Android widget launch bridge', () {
    test('declares a private launcher bridge and forwards widget actions to MainActivity', () async {
      final manifest = await File('platform_assets/native/AndroidManifest.xml').readAsString();
      final bridge = await File('platform_assets/native/WidgetLaunchActivity.kt').readAsString();
      final preparation = await File('tool/patch_platforms.py').readAsString();

      expect(manifest, contains('android:name=".WidgetLaunchActivity"'));
      expect(manifest, contains('android:exported="false"'));
      expect(manifest, contains('android.intent.category.LAUNCHER'));
      expect(bridge, contains('MainActivity::class.java'));
      expect(bridge, contains('action = widgetIntent.action'));
      expect(bridge, contains('data = widgetIntent.data'));
      expect(preparation, contains('WidgetLaunchActivity.kt'));
      final checkedInManifest = await File('android/app/src/main/AndroidManifest.xml').readAsString();
      final appDelegate = await File('platform_assets/native/AppDelegate.swift').readAsString();
      expect(checkedInManifest, contains('android:name=".WidgetLaunchActivity"'));
      expect(preparation, contains('AndroidManifest.xml : activité relais privée du widget ajoutée.'));
      expect(appDelegate, contains('import home_widget'));
      expect(appDelegate, contains('HomeWidgetBackgroundWorker.setPluginRegistrantCallback'));
    });
  });

  group('iOS native bridge templates', () {
    test('the copied AppDelegate keeps MusicKit restore and local audio metadata', () async {
      final source = await File('platform_assets/native/AppDelegate.swift').readAsString();

      expect(source, contains('case "status":'));
      expect(source, contains('case "metadataForFile":'));
      expect(source, contains('case "set":'));
    });

    test('iOS media authorization uses valid SDK status types', () async {
      final source = await File('platform_assets/native/AppDelegate.swift').readAsString();
      final runner = await File('ios/Runner/AppDelegate.swift').readAsString();

      for (final swift in [source, runner]) {
        expect(swift, contains('strasseHasMediaLibraryAccess'));
        expect(swift, isNot(contains('hasMediaLibraryAccess')));
        expect(swift, isNot(contains('.limited')));
        expect(swift, contains('if status == .authorized'));
      }
    });

    test('iOS navigation PiP uses AVKit sample buffers and starts on app background', () async {
      final source = await File('platform_assets/native/AppDelegate.swift').readAsString();
      final runner = await File('ios/Runner/AppDelegate.swift').readAsString();

      for (final swift in [source, runner]) {
        expect(swift, contains('import AVKit'));
        expect(swift, contains('AVPictureInPictureController.ContentSource'));
        expect(swift, contains('sampleBufferDisplayLayer: layer'));
        expect(swift, contains('canStartPictureInPictureAutomaticallyFromInline = true'));
        expect(swift, contains('updateNavigationPiPFrame'));
        expect(swift, contains('case "enterNavigationPiP":'));
        expect(swift, contains('startIfPossible()'));
        expect(swift, contains('retriesRemaining:'));
        expect(swift, contains('applicationState != .active'));
      }
    });

    test('the checked-in iOS bundle declares the MusicKit privacy purpose', () async {
      final infoPlist = await File('ios/Runner/Info.plist').readAsString();

      expect(infoPlist, contains('<key>NSAppleMusicUsageDescription</key>'));
    });

    test('the platform preparation script refuses an incomplete native template', () async {
      final script = await File('tool/patch_platforms.py').readAsString();

      expect(script, contains('required_handlers = (\'case "status":\', \'case "metadataForFile":\')'));
      expect(script, contains('Refus de l\'appliquer pour ne pas supprimer la restauration MusicKit'));
    });
  });
}
