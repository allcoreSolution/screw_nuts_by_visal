import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/screens/level_select_screen.dart';
import 'package:onscrewnuts/ui/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('GameStore Non-Linear Unlock Logic', () {
    test('unlockLevelWithCoins checks balance, deducts cost, and unlocks only that level', () async {
      final store = GameStore();
      await store.init();
      expect(store.isLevelUnlocked(321), isFalse);

      // Default coins (200) < Master single unlock cost (300)
      expect(store.unlockLevelWithCoins(321), isFalse);
      expect(store.isLevelUnlocked(321), isFalse);

      store.coins = 500;
      expect(store.unlockLevelWithCoins(321), isTrue);
      expect(store.coins, 200);
      expect(store.isLevelUnlocked(321), isTrue);
      // Lower levels remain locked (no accidental mass unlock)
      expect(store.isLevelUnlocked(320), isFalse);
      expect(store.isLevelUnlocked(2), isFalse);
    });

    test('unlockLevelViaAd unlocks without spending coins', () async {
      final store = GameStore();
      await store.init();
      final beforeCoins = store.coins;

      expect(store.unlockLevelViaAd(421), isTrue);
      expect(store.coins, beforeCoins);
      expect(store.isLevelUnlocked(421), isTrue);
      expect(store.isLevelUnlocked(420), isFalse);
    });

    test('unlockFullTierWithCoins unlocks all 100 Master levels without unlocking Legend', () async {
      final store = GameStore();
      await store.init();
      store.coins = 1500;

      expect(store.unlockFullTierWithCoins(LevelTier.master), isTrue);
      expect(store.coins, 300); // 1500 - 1200
      expect(store.isTierFullyUnlocked(LevelTier.master), isTrue);
      for (int l = 321; l <= 420; l++) {
        expect(store.isLevelUnlocked(l), isTrue, reason: 'Master L$l should be unlocked');
      }
      expect(store.isLevelUnlocked(421), isFalse);
      expect(store.isLevelUnlocked(20), isFalse);
    });

    test('non-linear win: clearing early-unlocked Level 36 unlocks 37 but keeps 2-35 locked', () async {
      final store = GameStore();
      await store.init();
      store.unlockLevelViaAd(36);
      store.loadLevel(36);

      // Simulate winning Level 36 cleanly
      for (final s in store.screws) {
        s.state = ScrewState.collected;
      }
      store.waitingHoles.fillRange(0, store.waitingHoles.length, null);
      // Use broom/hammer or trigger win via clearing last screw on board
      store.screws.last.state = ScrewState.pinned;
      store.screws.last.iceLayers = 0;
      for (final p in store.plates) {
        if (p.spec.id != store.screws.last.spec.plateId) {
          p.state = PlatePhysicsState.removed;
        }
      }
      // Match an active toolbox color so tapping last screw immediately triggers win
      store.toolboxes.first.color = store.screws.last.spec.color;
      store.toolboxes.first.filledCount = 0;
      expect(store.tapScrew(store.screws.last), isTrue);
      expect(store.status, LevelStatus.won);

      expect(store.isLevelUnlocked(37), isTrue);
      expect(store.isLevelUnlocked(35), isFalse);
      expect(store.isLevelUnlocked(2), isFalse);
    });

    test('unlocked levels and tiers persist across app restart', () async {
      final a = GameStore();
      await a.init();
      a.coins = 2000;
      expect(a.unlockLevelViaAd(15), isTrue);
      expect(a.unlockFullTierWithCoins(LevelTier.legend), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final b = GameStore();
      await b.init();
      expect(b.isLevelUnlocked(15), isTrue);
      expect(b.isTierFullyUnlocked(LevelTier.legend), isTrue);
      expect(b.isLevelUnlocked(500), isTrue);
      expect(b.isLevelUnlocked(14), isFalse);
    });

    test('early-unlocking Level 75 via Ad does not bypass Royal Master theme until cleared', () async {
      final store = GameStore();
      await store.init();
      store.unlockLevelViaAd(75);
      expect(store.isLevelUnlocked(75), isTrue);
      expect(store.isThemeUnlocked(ThemeRegistry.royalMaster), isFalse);

      // Once cleared (stars recorded), milestone theme unlocks!
      store.levelStars[75] = 3;
      expect(store.isThemeUnlocked(ThemeRegistry.royalMaster), isTrue);
    });

    test('debug unlock all and reset progress work cleanly', () async {
      final store = GameStore();
      await store.init();

      store.unlockAllLevelsForDebug();
      expect(store.isLevelUnlocked(1), isTrue);
      expect(store.isLevelUnlocked(36), isTrue);
      expect(store.isLevelUnlocked(95), isTrue);

      store.resetProgressForDebug();
      expect(store.highestLevel, 1);
      expect(store.isLevelUnlocked(1), isTrue);
      expect(store.isLevelUnlocked(36), isFalse);
      expect(store.isLevelUnlocked(95), isFalse);
    });
  });

  group('Unlock UI Flows', () {
    testWidgets('Tapping locked Master tile opens UnlockLevelDialog and unlocks via coins',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.coins = 500;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const Key('tier_card_master')),
        200,
      );
      await tester.tap(find.byKey(const Key('tier_card_master')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('level_tile_321')));
      await tester.pumpAndSettle();

      expect(find.text('UNLOCK LEVEL 321'), findsWidgets);
      expect(find.byKey(const Key('unlock_level_ad_btn')), findsOneWidget);
      expect(find.byKey(const Key('unlock_level_coins_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('unlock_level_coins_btn')));
      await tester.pumpAndSettle();

      expect(store.isLevelUnlocked(321), isTrue);
      expect(store.coins, 200);
    });

    testWidgets('Tapping UNLOCK on Legend Tier header opens UnlockTierDialog and unlocks all 80 levels',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.coins = 2000;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const Key('tier_card_legend')),
        250,
      );
      await tester.tap(find.byKey(const Key('tier_card_legend')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('unlock_tier_btn_legend')));
      await tester.pumpAndSettle();

      expect(find.text('UNLOCK LEGEND TIER'), findsWidgets);
      expect(find.byKey(const Key('unlock_tier_entry_ad_btn')), findsOneWidget);
      expect(find.byKey(const Key('unlock_tier_full_coins_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('unlock_tier_full_coins_btn')));
      await tester.pumpAndSettle();

      expect(store.isTierFullyUnlocked(LevelTier.legend), isTrue);
      expect(store.isLevelUnlocked(500), isTrue);
      expect(store.coins, 200);
    });

    testWidgets('SettingsScreen debug tile unlocks all levels in debug mode',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: SettingsScreen(store: store)));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const Key('debug_unlock_all_tile')),
        120,
      );
      await tester.tap(find.byKey(const Key('debug_unlock_all_tile')));
      await tester.pump();

      expect(store.isLevelUnlocked(55), isTrue);
      expect(store.isLevelUnlocked(75), isTrue);
    });
  });
}
