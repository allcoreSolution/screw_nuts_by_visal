import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/data/shop_catalog.dart';
import 'package:onscrewnuts/levels/level_generator.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/app_theme.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/screens/shop_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
  });

  group('LevelGenerator Solvability Invariants', () {
    test('Levels 1 to 20 have valid 3x color triplets for every screw color', () {
      for (int lvl = 1; lvl <= 20; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.plates.isNotEmpty, isTrue, reason: 'Level $lvl must have plates');
        expect(def.screws.length % 3, 0, reason: 'Level $lvl screw total must be multiple of 3');

        final counts = <ScrewColor, int>{};
        for (final s in def.screws) {
          counts[s.color] = (counts[s.color] ?? 0) + 1;
        }
        for (final entry in counts.entries) {
          expect(
            entry.value % 3,
            0,
            reason: 'Level $lvl color ${entry.key} has ${entry.value} screws (not multiple of 3)',
          );
        }
      }
    });
  });

  group('GameStore 2D Physics & Booster Logic', () {
    test('Unscrewing a 2-screw plate transitions it to swinging, then falling when empty', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

      // Top plate in Level 1 is p1_bar with 2 screws (s1, s2)
      final plate = store.plates.firstWhere((p) => p.spec.id == 'p1_bar');
      expect(plate.state, PlatePhysicsState.fixed);

      final s1 = store.screws.firstWhere((s) => s.spec.id == 's1');
      final s2 = store.screws.firstWhere((s) => s.spec.id == 's2');

      expect(store.tapScrew(s1), isTrue);
      expect(plate.state, PlatePhysicsState.swinging);

      final angleBefore = plate.angle;
      for (int i = 0; i < 15; i++) {
        store.tick(0.016);
      }
      expect(plate.angle, isNot(angleBefore));

      expect(store.tapScrew(s2), isTrue);
      expect(plate.state, PlatePhysicsState.falling);

      final yBefore = plate.position.dy;
      for (int i = 0; i < 20; i++) {
        store.tick(0.016);
      }
      expect(plate.position.dy, greaterThan(yBefore));
    });

    test('Drill booster expands waiting holes from 5 to 6', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);

      expect(store.waitingHoles.length, 5);
      expect(store.drillCount, 0);

      // Buy Drill using 100 coins
      expect(store.acquireBooster(BoosterType.drill, viaAd: false), isTrue);
      expect(store.coins, 100);
      expect(store.drillCount, 1);

      // Use Drill
      expect(store.useDrill(), isTrue);
      expect(store.waitingHoles.length, 6);
      expect(store.drillCount, 0);
    });

    test('Shop bundle purchase credits coins and all boosters', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);

      store.purchaseShopProduct(ShopCatalog.beginnerBundle);
      expect(store.coins, 500); // 200 + 300
      expect(store.drillCount, 1); // 0 + 1
      expect(store.hammerCount, 2); // 1 + 1
      expect(store.broomCount, 2); // 1 + 1
    });
  });

  group('OnScrewNuts UI Widget Tests', () {
    testWidgets('GameScreen renders Level 2 HUD, boosters, and Hammer mode banner cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(home: GameScreen(store: store)),
      );
      await tester.pump();

      expect(find.text('LEVEL 2'), findsWidgets);
      expect(find.text('0%'), findsWidgets);
      expect(find.byKey(const Key('booster_drill')), findsOneWidget);
      expect(find.byKey(const Key('booster_hammer')), findsOneWidget);
      expect(find.byKey(const Key('booster_broom')), findsOneWidget);

      // Tap Hammer (count=1) -> shows "Tap on glass to smash"
      await tester.tap(find.byKey(const Key('booster_hammer')));
      await tester.pump();
      expect(find.text('Tap on glass to smash'), findsOneWidget);

      // Cancel hammer mode
      await tester.tap(find.byKey(const Key('cancel_hammer_button')));
      await tester.pump();
      expect(find.byKey(const Key('booster_drill')), findsOneWidget);

      // Tap Drill (count=0) -> opens DRILL Purchase Modal
      await tester.tap(find.byKey(const Key('booster_drill')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('DRILL'), findsOneWidget);
      expect(find.text('Add a hole'), findsOneWidget);
      expect(find.text('FREE'), findsWidgets);
      expect(find.text('BEGINNER BUNDLE'), findsWidgets);
    });

    testWidgets('ShopScreen renders all Bundles and Coin Packs without overflow',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(home: ShopScreen(store: store)),
      );
      await tester.pump();

      expect(find.text('SHOP'), findsWidgets);
      expect(find.text('BEGINNER BUNDLE'), findsWidgets);
      expect(find.text('MASTER BUNDLE'), findsWidgets);
      expect(find.text('MEGA BUNDLE'), findsWidgets);
      expect(find.text('POPULAR'), findsOneWidget);
    });
  });
}
