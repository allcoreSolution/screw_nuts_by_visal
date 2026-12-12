import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/dialogs/booster_modal.dart';
import 'package:onscrewnuts/ui/dialogs/daily_reward_dialog.dart';
import 'package:onscrewnuts/ui/dialogs/game_dialogs.dart';
import 'package:onscrewnuts/ui/dialogs/unlock_level_dialog.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/screens/level_select_screen.dart';
import 'package:onscrewnuts/ui/screens/main_menu_screen.dart';
import 'package:onscrewnuts/ui/screens/settings_screen.dart';
import 'package:onscrewnuts/ui/screens/shop_screen.dart';
import 'package:onscrewnuts/ui/screens/splash_screen.dart';
import 'package:onscrewnuts/ui/screens/themes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('Play Store Release Readiness & Configuration Audit', () {
    test('Android Gradle, Manifest, ProGuard, and Bundle IDs use com.allcore.onscrewnuts with no placeholders',
        () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle.contains('applicationId = "com.allcore.onscrewnuts"'), isTrue);
      expect(gradle.contains('namespace = "com.allcore.onscrewnuts"'), isTrue);
      expect(gradle.contains('com.example'), isFalse);
      expect(gradle.contains('isMinifyEnabled = true'), isTrue);
      expect(gradle.contains('isShrinkResources = true'), isTrue);
      expect(gradle.contains('key.properties'), isTrue);

      expect(File('android/app/proguard-rules.pro').existsSync(), isTrue);
      expect(File('android/key.properties.example').existsSync(), isTrue);
      expect(
        File('android/app/src/main/kotlin/com/allcore/onscrewnuts/MainActivity.kt').existsSync(),
        isTrue,
      );
      expect(
        Directory('android/app/src/main/kotlin/com/example').existsSync(),
        isFalse,
        reason: 'Duplicate com.example MainActivity directory must be removed',
      );

      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest.contains('android:screenOrientation="portrait"'), isTrue);
      expect(manifest.contains('android.permission.VIBRATE'), isTrue);

      final gitignore = File('.gitignore').readAsStringSync();
      expect(gitignore.contains('/android/key.properties'), isTrue);
      expect(gitignore.contains('*.jks'), isTrue);

      final gameScreenSrc = File('lib/ui/screens/game_screen.dart').readAsStringSync();
      expect(gameScreenSrc.contains('AD BANNER SPACE'), isFalse);
      expect(gameScreenSrc.contains('READY FOR ADMOB'), isFalse);
    });

    testWidgets('Zero RenderFlex overflows across 4 device sizes (320px small phone to 768px tablet) & 1.25x font scale',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 3);
      store.claimDaily();

      final testConfigs = <(String, Size, double)>[
        ('small_320x568', const Size(320, 568), 1.0),
        ('compact_360x640', const Size(360, 640), 1.0),
        ('standard_390x844_large_font', const Size(390, 844), 1.25),
        ('tablet_768x1024', const Size(768, 1024), 1.0),
      ];

      addTearDown(tester.view.resetPhysicalSize);

      final failures = <String>[];

      for (final (label, size, scale) in testConfigs) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        Future<void> pumpAndAssertClean(String name, Widget widget) async {
          final captured = <String>[];
          final prevOnError = FlutterError.onError;
          FlutterError.onError = (FlutterErrorDetails details) {
            captured.add(details.exceptionAsString().split('\n').first);
          };
          try {
            await tester.pumpWidget(
              MaterialApp(
                key: ValueKey('${label}_$name'),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: child!,
                ),
                home: widget,
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 220));
          } finally {
            FlutterError.onError = prevOnError;
          }
          final extra = tester.takeException();
          if (extra != null) {
            captured.add(extra.toString().split('\n').first);
          }
          if (captured.isNotEmpty) {
            failures.add('$label | $name: ${captured.toSet().join(" ; ")}');
          }
        }

        // All 7 Screens
        await pumpAndAssertClean(
          'SplashScreen',
          SplashScreen(store: store, splashDuration: const Duration(seconds: 10)),
        );
        await pumpAndAssertClean('MainMenuScreen', MainMenuScreen(store: store));
        await pumpAndAssertClean('LevelSelectScreen', LevelSelectScreen(store: store));
        await pumpAndAssertClean(
          'LevelSelectGrid',
          LevelSelectScreen(store: store, initialTier: LevelTier.legend),
        );
        await pumpAndAssertClean('GameScreen', GameScreen(store: store));
        await pumpAndAssertClean('SettingsScreen', SettingsScreen(store: store));
        await pumpAndAssertClean('ShopScreen', ShopScreen(store: store));
        await pumpAndAssertClean('ThemesScreen', ThemesScreen(store: store));

        // All Core Dialogs
        await pumpAndAssertClean(
          'DailyRewardDialog',
          Scaffold(body: DailyRewardDialog(store: store)),
        );
        await pumpAndAssertClean(
          'LevelWinDialog',
          Scaffold(body: LevelWinDialog(store: store)),
        );
        await pumpAndAssertClean(
          'LevelFailedDialog',
          Scaffold(body: LevelFailedDialog(store: store)),
        );
        await pumpAndAssertClean(
          'PauseSettingsDialog',
          Scaffold(body: PauseSettingsDialog(store: store)),
        );
        await pumpAndAssertClean(
          'DrillModal',
          Scaffold(body: BoosterPurchaseModal(store: store, boosterType: BoosterType.drill)),
        );
        await pumpAndAssertClean(
          'HammerModal',
          Scaffold(body: BoosterPurchaseModal(store: store, boosterType: BoosterType.hammer)),
        );
        await pumpAndAssertClean(
          'UnlockLevelDialog',
          Scaffold(body: UnlockLevelDialog(store: store, level: 421)),
        );
        await pumpAndAssertClean(
          'UnlockTierDialog',
          Scaffold(body: UnlockTierDialog(store: store, tier: LevelTier.legend)),
        );
      }

      expect(
        failures,
        isEmpty,
        reason: 'Found ${failures.length} UI overflow/layout issue(s):\n${failures.join('\n')}',
      );
    });
  });
}
