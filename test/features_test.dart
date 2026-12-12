import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/levels/level_generator.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/purchase_service.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/app_theme.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/screens/level_select_screen.dart';
import 'package:onscrewnuts/ui/screens/main_menu_screen.dart';
import 'package:onscrewnuts/ui/screens/themes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('Level generator', () {
    test('Levels 21 to 60 also keep the 3x colour triplet guarantee', () {
      for (int lvl = 21; lvl <= 60; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.screws.length % 3, 0, reason: 'Level $lvl screw total');
        final counts = <ScrewColor, int>{};
        for (final s in def.screws) {
          counts[s.color] = (counts[s.color] ?? 0) + 1;
        }
        for (final e in counts.entries) {
          expect(e.value % 3, 0, reason: 'Level $lvl colour ${e.key}');
        }
      }
    });
  });

  group('Daily reward', () {
    test('claims once per day, grows each day, resets after a gap', () async {
      final store = GameStore();
      await store.init();
      final d1 = DateTime(2026, 12, 5);

      expect(store.canClaimDaily(now: d1), isTrue);
      expect(store.claimDaily(now: d1), 50);
      expect(store.coins, 250);
      expect(store.canClaimDaily(now: d1), isFalse);
      expect(store.claimDaily(now: d1), 0);

      expect(store.claimDaily(now: DateTime(2026, 12, 6)), 75);
      expect(store.claimDaily(now: DateTime(2026, 12, 9)), 50); // missed days
    });

    test('moving the phone clock backwards cannot claim again', () async {
      final store = GameStore();
      await store.init();
      store.claimDaily(now: DateTime(2026, 12, 5));
      expect(store.canClaimDaily(now: DateTime(2026, 12, 4)), isFalse);
      expect(store.claimDaily(now: DateTime(2026, 12, 4)), 0);
    });

    test('day 7 gives 500 coins plus a free Hammer, then the streak restarts', () async {
      final store = GameStore();
      await store.init();
      final hammersBefore = store.hammerCount;
      int total = 0;
      for (int d = 1; d <= 7; d++) {
        total += store.claimDaily(now: DateTime(2026, 12, d));
      }
      expect(total, 50 + 75 + 100 + 150 + 200 + 300 + 500);
      expect(store.hammerCount, hammersBefore + 1);
      expect(store.claimDaily(now: DateTime(2026, 12, 8)), 50);
    });
  });

  group('Themes', () {
    test('free, level-gated and coin-gated unlock rules', () async {
      final store = GameStore();
      await store.init();

      expect(store.isThemeUnlocked(ThemeRegistry.classic), isTrue);
      expect(store.isThemeUnlocked(ThemeRegistry.night), isTrue);
      expect(store.isThemeUnlocked(ThemeRegistry.ocean), isFalse);
      store.highestLevel = 10;
      expect(store.isThemeUnlocked(ThemeRegistry.ocean), isTrue);

      expect(store.buyTheme(ThemeRegistry.candy), isFalse); // 200 < 500 coins
      store.coins = 600;
      expect(store.buyTheme(ThemeRegistry.candy), isTrue);
      expect(store.coins, 100);
      expect(store.selectedThemeId, 'candy');
      expect(AppTheme.boardCreamBg, ThemeRegistry.candy.bg);
    });

    test('a locked theme cannot be selected', () async {
      final store = GameStore();
      await store.init();
      expect(store.selectTheme('space'), isFalse);
      expect(store.selectedThemeId, 'classic');
    });

    test('theme choice is saved and restored on next launch', () async {
      final a = GameStore();
      await a.init();
      expect(a.selectTheme('night'), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      ThemeRegistry.setActive(ThemeRegistry.classic);
      final b = GameStore();
      await b.init();
      expect(b.selectedThemeId, 'night');
      expect(ThemeRegistry.active.id, 'night');
    });

    test('every theme has unique id and a way to unlock', () {
      final ids = ThemeRegistry.all.map((t) => t.id).toSet();
      expect(ids.length, ThemeRegistry.all.length);
      for (final t in ThemeRegistry.all) {
        expect(t.isFree || t.unlockLevel > 0 || t.unlockCoins > 0, isTrue);
      }
    });
  });

  group('Purchases', () {
    test('default purchase service approves in debug so the shop is testable', () async {
      final ok = await PurchaseService.instance.buy(
        const ShopProduct(id: 'coins_300', title: '300', coins: 300, priceLabel: '₹200.00'),
      );
      expect(ok, isTrue); // tests run in debug mode; release builds refuse
    });
  });

  group('New screens', () {
    testWidgets('Main menu opens Level Select; locked levels show a hint', (tester) async {
      final store = GameStore();
      await store.init();
      store.claimDaily(); // so the daily dialog does not cover the menu

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: MainMenuScreen(store: store)));
      await tester.pump();

      expect(find.byKey(const Key('play_button')), findsOneWidget);
      expect(find.byKey(const Key('levels_button')), findsOneWidget);
      expect(find.byKey(const Key('shop_button')), findsOneWidget);
      expect(find.byKey(const Key('themes_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('levels_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LevelSelectScreen), findsOneWidget);
      expect(find.byKey(const Key('tier_card_easy')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tier_card_easy')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('level_tile_5')));
      await tester.pumpAndSettle();
      expect(find.text('UNLOCK LEVEL 5'), findsWidgets);
    });

    testWidgets('Level 1 tile starts the game screen', (tester) async {
      final store = GameStore();
      await store.init();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();
      await tester.tap(find.byKey(const Key('tier_card_easy')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('level_tile_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('pause_button')), findsOneWidget);
    });

    testWidgets('Themes screen applies an unlocked theme', (tester) async {
      final store = GameStore();
      await store.init();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: ThemesScreen(store: store)));
      await tester.pump();

      expect(find.byKey(const Key('theme_card_classic')), findsOneWidget);
      expect(find.text('SELECTED'), findsWidgets);

      await tester.tap(find.byKey(const Key('apply_night')));
      await tester.pump();
      expect(store.selectedThemeId, 'night');
      expect(ThemeRegistry.active.id, 'night');
    });
  });
}
