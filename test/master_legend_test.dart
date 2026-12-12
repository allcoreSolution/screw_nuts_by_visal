import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/levels/level_builder_helpers.dart';
import 'package:onscrewnuts/levels/level_generator.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/app_theme.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/screens/level_select_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('All 120 Levels Invariants (Easy -> Expert -> Master -> Legend)', () {
    test('Levels 1 to 120 maintain strict 3x triplets, valid refs, safe bounds, and open start', () async {
      final store = GameStore();
      await store.init();

      for (int lvl = 1; lvl <= 120; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.plates.isNotEmpty, isTrue, reason: 'Level $lvl must have plates');
        expect(def.screws.isNotEmpty, isTrue, reason: 'Level $lvl must have screws');
        expect(def.screws.length % 3, 0, reason: 'Level $lvl total screws must be 3x');

        final plateIds = <String>{};
        final plateById = <String, PlateSpec>{};
        for (final p in def.plates) {
          expect(plateIds.add(p.id), isTrue, reason: 'Duplicate plateId ${p.id} in L$lvl');
          plateById[p.id] = p;
        }

        final screwIds = <String>{};
        final screwById = <String, ScrewSpec>{};
        final colorCounts = <ScrewColor, int>{};
        for (final s in def.screws) {
          expect(screwIds.add(s.id), isTrue, reason: 'Duplicate screwId ${s.id} in L$lvl');
          screwById[s.id] = s;
          final owner = plateById[s.plateId];
          expect(owner, isNotNull, reason: 'Orphan screw ${s.id} in L$lvl');

          final world = LevelBuilderHelpers.worldPosOf(owner!, s.localOffset);
          expect(world.dx.abs(), lessThanOrEqualTo(160.0),
              reason: 'Screw ${s.id} X out of bounds (${world.dx}) in L$lvl');
          expect(world.dy.abs(), lessThanOrEqualTo(175.0),
              reason: 'Screw ${s.id} Y out of bounds (${world.dy}) in L$lvl');

          colorCounts[s.color] = (colorCounts[s.color] ?? 0) + 1;
        }

        for (final entry in colorCounts.entries) {
          expect(entry.value % 3, 0,
              reason: 'L$lvl color ${entry.key} has ${entry.value} screws (not 3x)');
        }

        // Verify Key -> Lock hierarchy has zero cycles (key strictly above locked screw)
        for (final s in def.screws) {
          if (s.lockedByScrewId != null) {
            final key = screwById[s.lockedByScrewId!];
            expect(key, isNotNull, reason: 'Missing key ${s.lockedByScrewId} in L$lvl');
            expect(key!.isKey, isTrue, reason: 'Key ${key.id} must have isKey=true in L$lvl');
            final keyLayer = plateById[key.plateId]!.layer;
            final lockLayer = plateById[s.plateId]!.layer;
            expect(keyLayer, greaterThan(lockLayer),
                reason: 'Key ${key.id} (L$keyLayer) must be above lock ${s.id} (L$lockLayer) in L$lvl');
          }
        }

        // Verify starting board always has at least 2 unblocked & unlocked moves
        store.loadLevel(lvl);
        final accessibleStart = store.screws
            .where((s) => s.isOnBoard && !store.isScrewBlocked(s) && !store.isScrewLocked(s))
            .length;
        expect(accessibleStart, greaterThanOrEqualTo(2),
            reason: 'Level $lvl has only $accessibleStart accessible starting screws');
      }
    });

    test('Master Tier (321-420) has Steel-on-Wood silhouettes with key-locks & 6-7 colors', () {
      final names = <String>{};
      int brushedSteelLevels = 0;
      int crescentLevels = 0;
      for (int lvl = 321; lvl <= 340; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.master, reason: 'L$lvl should be Master');
        expect(names.add(def.name), isTrue, reason: 'Duplicate Master name ${def.name}');
        expect(def.screws.length, inInclusiveRange(27, 36), reason: 'L$lvl screw count');
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(6, 7), reason: 'L$lvl color count');
        expect(def.screws.any((s) => s.isKey), isTrue, reason: 'L$lvl should have a key screw');
        expect(def.screws.any((s) => s.lockedByScrewId != null), isTrue,
            reason: 'L$lvl should have a locked screw');
        expect(def.plates.any((p) => p.material == PlateMaterial.woodPlank), isTrue,
            reason: 'L$lvl should include carved wood base silhouettes');
        if (def.plates.any((p) => p.material == PlateMaterial.brushedSteel)) {
          brushedSteelLevels++;
        }
        if (def.plates.any((p) => p.shape == PlateShapeType.crescent)) {
          crescentLevels++;
        }
      }
      expect(brushedSteelLevels, 20, reason: 'All 20 Master showcase levels should use brushedSteel plates');
      expect(crescentLevels, greaterThanOrEqualTo(6),
          reason: 'Multiple Master silhouettes should exercise the crescent shape');
      expect(LevelGenerator.generate(321).name, 'Panda Cub');
      expect(LevelGenerator.generate(322).name, 'Palm Island');
      expect(LevelGenerator.generate(323).name, 'Fairy Castle');
      expect(LevelGenerator.generate(324).name, 'Spider Acrobat');
      expect(LevelGenerator.generate(325).name, 'Pirate Ranger');
      expect(LevelGenerator.generate(326).name, 'Mythic Warrior');
      expect(LevelGenerator.generate(330).name, 'Warrior King');
      expect(LevelGenerator.generate(340).name, 'Master Steel Crown');
      expect(LevelGenerator.generate(370).isBoss, isTrue);
      expect(LevelGenerator.generate(420).isBoss, isTrue);
    });

    test('Legend Tier (421-500) has ice seals, key-locks & up to 8 colors ending with Boss L500', () {
      final names = <String>{};
      for (int lvl = 421; lvl <= 440; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.legend, reason: 'L$lvl should be Legend');
        expect(names.add(def.name), isTrue, reason: 'Duplicate Legend name ${def.name}');
        expect(def.screws.length, inInclusiveRange(36, 48), reason: 'L$lvl screw count');
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(7, 8), reason: 'L$lvl color count');
        expect(def.screws.any((s) => s.isKey), isTrue, reason: 'L$lvl should have a key screw');
        expect(def.screws.any((s) => s.isFrozen), isTrue, reason: 'L$lvl should have ice screws');
      }
      // Later Legend levels exercise all 8 screw colors
      expect(LevelGenerator.generate(440).screws.map((s) => s.color).toSet().length, 8);
      expect(LevelGenerator.generate(460).isBoss, isTrue);
      expect(LevelGenerator.generate(500).isBoss, isTrue);
    });
  });

  group('Master & Legend Gameplay Mechanics', () {
    test('Key screw unlocks paired padlock screw when removed', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 321);

      final lockedScrew = store.screws.firstWhere((s) => s.spec.lockedByScrewId != null);
      final keyScrew = store.screws.firstWhere((s) => s.spec.id == lockedScrew.spec.lockedByScrewId);

      expect(store.isScrewLocked(lockedScrew), isTrue);
      expect(store.tapScrew(lockedScrew), isFalse);
      expect(lockedScrew.blockedShake, greaterThan(0));

      // Clear any upper plates blocking the key screw if needed, then tap the key
      expect(store.isScrewBlocked(keyScrew), isFalse);
      expect(store.tapScrew(keyScrew), isTrue);
      expect(store.isScrewLocked(lockedScrew), isFalse);
      expect(lockedScrew.unlockFlash, greaterThan(0));
    });

    test('Legend Ice screw cracks frost on 1st tap and unscrews on 2nd tap', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 421);

      // Find an unblocked, unlocked frozen screw (or clear upper plates until one is free)
      BoardScrew? frozen = store.screws.where((s) => s.isFrozen).first;
      // Remove any plates strictly above its owner so we can test direct interaction
      final ownerLayer = store.plates.firstWhere((p) => p.spec.id == frozen.spec.plateId).spec.layer;
      for (final p in store.plates) {
        if (p.spec.layer > ownerLayer) {
          p.state = PlatePhysicsState.removed;
        }
      }

      expect(frozen.isFrozen, isTrue);
      // 1st tap shatters frost, screw remains on board
      expect(store.tapScrew(frozen), isTrue);
      expect(frozen.isFrozen, isFalse);
      expect(frozen.isOnBoard, isTrue);
      expect(frozen.unlockFlash, greaterThan(0));

      // 2nd tap unscrews it off the board
      expect(store.tapScrew(frozen), isTrue);
      expect(frozen.isOnBoard, isFalse);
    });

    test('Hexagon and Cross plates accurately hit-test inside and outside', () {
      final hex = GlassPlate(
        spec: const PlateSpec(
          id: 'h',
          shape: PlateShapeType.hexagon,
          center: Offset.zero,
          size: Size(120, 120),
          layer: 0,
          color: PlatePalette.lavender,
        ),
      );
      expect(hex.containsWorldPoint(Offset.zero), isTrue);
      expect(hex.containsWorldPoint(const Offset(0, -55)), isTrue);
      expect(hex.containsWorldPoint(const Offset(60, 60)), isFalse);

      final cross = GlassPlate(
        spec: const PlateSpec(
          id: 'c',
          shape: PlateShapeType.cross,
          center: Offset.zero,
          size: Size(160, 160),
          layer: 0,
          color: PlatePalette.coral,
        ),
      );
      expect(cross.containsWorldPoint(Offset.zero), isTrue);
      expect(cross.containsWorldPoint(const Offset(70, 0)), isTrue);
      expect(cross.containsWorldPoint(const Offset(0, 70)), isTrue);
      expect(cross.containsWorldPoint(const Offset(60, 60)), isFalse);

      final crescent = GlassPlate(
        spec: const PlateSpec(
          id: 'cr',
          shape: PlateShapeType.crescent,
          center: Offset.zero,
          size: Size(140, 50),
          layer: 0,
          color: PlatePalette.steelMid,
          material: PlateMaterial.brushedSteel,
        ),
      );
      expect(crescent.containsWorldPoint(const Offset(0, -8)), isTrue);
      expect(crescent.containsWorldPoint(const Offset(40, -5)), isTrue);
      expect(crescent.containsWorldPoint(const Offset(0, 22)), isFalse);
      expect(crescent.containsWorldPoint(const Offset(80, 0)), isFalse);
    });

    test('Master and Legend milestone themes unlock at Levels 65, 75, and 95', () async {
      final store = GameStore();
      await store.init();
      expect(store.isThemeUnlocked(ThemeRegistry.steelTimber), isFalse);
      expect(store.isThemeUnlocked(ThemeRegistry.royalMaster), isFalse);
      expect(store.isThemeUnlocked(ThemeRegistry.obsidianLegend), isFalse);

      store.highestLevel = 65;
      expect(store.isThemeUnlocked(ThemeRegistry.steelTimber), isTrue);
      expect(store.isThemeUnlocked(ThemeRegistry.royalMaster), isFalse);

      store.highestLevel = 75;
      expect(store.isThemeUnlocked(ThemeRegistry.royalMaster), isTrue);
      expect(store.isThemeUnlocked(ThemeRegistry.obsidianLegend), isFalse);

      store.highestLevel = 95;
      expect(store.isThemeUnlocked(ThemeRegistry.obsidianLegend), isTrue);
    });
  });

  group('Master & Legend UI Widgets', () {
    testWidgets('LevelSelectScreen vertical Master (321-420) and Legend (421-500) cards open cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.highestLevel = 500;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      // Tap Master vertical card (321-420)
      await tester.scrollUntilVisible(find.byKey(const Key('tier_card_master')), 200);
      await tester.tap(find.byKey(const Key('tier_card_master')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_master')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_321')), findsOneWidget);

      // Go back to vertical list and tap Legend vertical card (421-500)
      await tester.tap(find.byKey(const Key('levels_back_btn')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const Key('tier_card_legend')), 250);
      await tester.tap(find.byKey(const Key('tier_card_legend')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_legend')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_421')), findsOneWidget);
    });

    testWidgets('GameScreen renders Master & Legend tier badges and mechanic hints',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 321);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      expect(find.text('LEVEL 321'), findsWidgets);
      expect(find.byKey(const Key('game_tier_badge_master')), findsOneWidget);
      expect(find.text('Panda Cub'), findsOneWidget);
      expect(find.byKey(const Key('mechanic_hint_pill')), findsOneWidget);

      // Verify other iconic Master Steel-on-Wood silhouettes render cleanly with Steel & Timber theme
      ThemeRegistry.setActive(ThemeRegistry.steelTimber);
      for (final lvl in [322, 323, 324, 325, 326, 330, 340]) {
        store.loadLevel(lvl);
        await tester.pump();
        expect(find.text('LEVEL $lvl'), findsWidgets);
        expect(find.byKey(const Key('game_tier_badge_master')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Master L$lvl rendered with exception');
      }

      // Load Legend Finale Boss (Level 500)
      store.loadLevel(500);
      await tester.pump();
      expect(find.text('LEVEL 500'), findsWidgets);
      expect(find.byKey(const Key('game_tier_badge_legend')), findsOneWidget);
      expect(find.text('LEGEND BOSS'), findsOneWidget);
      expect(find.text('Grand Emperor 500'), findsOneWidget);
    });
  });
}
