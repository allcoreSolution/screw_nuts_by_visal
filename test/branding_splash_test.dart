import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/ui/dialogs/game_dialogs.dart';
import 'package:onscrewnuts/ui/screens/main_menu_screen.dart';
import 'package:onscrewnuts/ui/screens/settings_screen.dart';
import 'package:onscrewnuts/ui/screens/splash_screen.dart';
import 'package:onscrewnuts/ui/widgets/cartoon_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
  });

  group('Official App Logo & Splash Screen Branding', () {
    test('Master app_logo.png and platform launcher icons exist with valid binary headers', () {
      void expectValidPng(String path) {
        final f = File(path);
        expect(f.existsSync(), isTrue, reason: 'Missing PNG: $path');
        final bytes = f.readAsBytesSync();
        expect(bytes.length, greaterThan(1000), reason: 'Too small PNG: $path');
        expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: 'Invalid PNG header: $path');
      }

      // Flutter master logo + dedicated full-screen splash artwork
      expectValidPng('assets/images/app_logo.png');
      expectValidPng('assets/images/splash_screen.png');

      // Android legacy mipmaps + adaptive foregrounds + native launch splash
      for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
        expectValidPng('android/app/src/main/res/mipmap-$density/ic_launcher.png');
        expectValidPng('android/app/src/main/res/drawable-$density/ic_launcher_foreground.png');
        expectValidPng('android/app/src/main/res/drawable-$density/launch_image.png');
      }
      expect(File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
      expect(File('android/app/src/main/res/values/colors.xml').existsSync(), isTrue);

      // iOS, Web, macOS, Windows
      expectValidPng('ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png');
      expectValidPng('web/icons/Icon-512.png');
      expectValidPng('macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png');

      final ico = File('windows/runner/resources/app_icon.ico');
      expect(ico.existsSync(), isTrue);
      final icoBytes = ico.readAsBytesSync();
      expect(icoBytes.sublist(0, 4), [0x00, 0x00, 0x01, 0x00], reason: 'Invalid ICO header');
    });

    testWidgets('SplashScreen renders official OnScrewNutsLogo and transitions to MainMenuScreen',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            store: store,
            splashDuration: const Duration(milliseconds: 300),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('splash_app_logo')), findsOneWidget);
      expect(find.byType(OnScrewNutsLogo), findsOneWidget);
      expect(find.byKey(const Key('splash_loading_bar')), findsOneWidget);
      expect(find.byKey(const Key('splash_developer_credit')), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.textContaining('Loading'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Advance past splashDuration + fade transition -> navigates to MainMenuScreen
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MainMenuScreen), findsOneWidget);
      expect(find.byType(OnScrewNutsLogo), findsOneWidget);
      expect(tester.takeException(), isNull);

      // SettingsScreen and PauseSettingsDialog also display the official OnScrewNutsLogo
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('settings_logo_test'), home: SettingsScreen(store: store)),
      );
      await tester.pump();
      expect(find.byKey(const Key('settings_app_logo')), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('pause_logo_test'),
          home: Scaffold(body: PauseSettingsDialog(store: store)),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('pause_app_logo')), findsOneWidget);
    });
  });
}
