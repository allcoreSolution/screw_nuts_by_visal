import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/dialogs/daily_reward_dialog.dart';
import 'package:onscrewnuts/ui/dialogs/game_dialogs.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/screens/level_select_screen.dart';
import 'package:onscrewnuts/ui/screens/main_menu_screen.dart';
import 'package:onscrewnuts/ui/screens/settings_screen.dart';
import 'package:onscrewnuts/ui/screens/shop_screen.dart';
import 'package:onscrewnuts/ui/screens/splash_screen.dart';
import 'package:onscrewnuts/ui/screens/themes_screen.dart';
import 'package:onscrewnuts/ui/widgets/developer_credit_badge.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('Developer Credit ("Developed by Vishal Chauhan") Coverage', () {
    test('Project & platform metadata files contain "Developed by Vishal Chauhan"', () {
      const files = [
        'pubspec.yaml',
        'README.md',
        'web/index.html',
        'web/manifest.json',
        'windows/runner/Runner.rc',
        'macos/Runner/Configs/AppInfo.xcconfig',
      ];
      for (final path in files) {
        final content = File(path).readAsStringSync();
        expect(
          content.contains(kDeveloperCreditText),
          isTrue,
          reason: '$path should include "$kDeveloperCreditText"',
        );
      }
    });

    testWidgets('All 7 core app screens render "Developed by Vishal Chauhan" cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // 1. SplashScreen
      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            store: store,
            splashDuration: const Duration(milliseconds: 200),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(kDeveloperCreditText), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 400));

      // 2. MainMenuScreen (navigated from Splash; may also auto-show DailyRewardDialog)
      expect(find.byType(MainMenuScreen), findsOneWidget);
      expect(find.byKey(const Key('home_developer_credit')), findsOneWidget);
      expect(find.text(kDeveloperCreditText), findsWidgets);

      // 3. LevelSelectScreen
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('levels_app'), home: LevelSelectScreen(store: store)),
      );
      await tester.pump();
      expect(find.byKey(const Key('levels_developer_credit')), findsOneWidget);
      expect(find.text(kDeveloperCreditText), findsOneWidget);

      // 4. SettingsScreen
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('settings_app'), home: SettingsScreen(store: store)),
      );
      await tester.pump();
      expect(find.byKey(const Key('settings_developer_tile')), findsOneWidget);
      expect(find.text(kDeveloperCreditText), findsWidgets);

      // 5. ShopScreen
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('shop_app'), home: ShopScreen(store: store)),
      );
      await tester.pump();
      expect(find.textContaining(kDeveloperCreditText), findsWidgets);

      // 6. ThemesScreen
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('themes_app'), home: ThemesScreen(store: store)),
      );
      await tester.pump();
      expect(find.byKey(const Key('themes_developer_credit')), findsOneWidget);
      expect(find.text(kDeveloperCreditText), findsOneWidget);

      // 7. GameScreen
      await tester.pumpWidget(
        MaterialApp(key: const ValueKey('game_app'), home: GameScreen(store: store)),
      );
      await tester.pump();
      expect(find.byKey(const Key('game_developer_credit')), findsOneWidget);
      expect(find.textContaining(kDeveloperCreditText), findsOneWidget);
    });

    testWidgets('Core game dialogs render "Developed by Vishal Chauhan"',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: PauseSettingsDialog(store: store))));
      await tester.pump();
      expect(find.text(kDeveloperCreditText), findsOneWidget);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: LevelWinDialog(store: store))));
      await tester.pump();
      expect(find.text(kDeveloperCreditText), findsOneWidget);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: LevelFailedDialog(store: store))));
      await tester.pump();
      expect(find.text(kDeveloperCreditText), findsOneWidget);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: DailyRewardDialog(store: store))));
      await tester.pump();
      expect(find.text(kDeveloperCreditText), findsOneWidget);
    });
  });
}
