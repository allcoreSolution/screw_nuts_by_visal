import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/levels/campaign_500_levels.dart';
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

  group('500-Level Campaign Engine & Invariants', () {
    test('All 500 levels (1-500) satisfy strict 3x triplets, bounds, acyclic key-locks, and open start',
        () async {
      final store = GameStore();
      await store.init();

      for (int lvl = 1; lvl <= LevelTierInfo.maxCampaignLevel; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.levelNumber, lvl);
        expect(def.tier, LevelTierInfo.forLevel(lvl), reason: 'Tier mismatch at L$lvl');
        expect(def.plates.isNotEmpty, isTrue, reason: 'L$lvl has no plates');
        expect(def.screws.isNotEmpty, isTrue, reason: 'L$lvl has no screws');
        expect(def.screws.length % 3, 0, reason: 'L$lvl total screws must be 3x');

        final plateById = <String, PlateSpec>{};
        for (final p in def.plates) {
          expect(plateById.containsKey(p.id), isFalse, reason: 'Duplicate plate ${p.id} in L$lvl');
          plateById[p.id] = p;
        }

        final screwById = <String, ScrewSpec>{};
        final colorCounts = <ScrewColor, int>{};
        for (final s in def.screws) {
          expect(screwById.containsKey(s.id), isFalse, reason: 'Duplicate screw ${s.id} in L$lvl');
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

        for (final e in colorCounts.entries) {
          expect(e.value % 3, 0, reason: 'L$lvl color ${e.key} has ${e.value} screws (not 3x)');
        }

        for (final s in def.screws) {
          if (s.lockedByScrewId != null) {
            final key = screwById[s.lockedByScrewId!];
            expect(key, isNotNull, reason: 'Missing key in L$lvl');
            expect(key!.isKey, isTrue);
            expect(
              plateById[key.plateId]!.layer,
              greaterThan(plateById[s.plateId]!.layer),
              reason: 'Key must be strictly above lock in L$lvl',
            );
          }
        }

        store.loadLevel(lvl);
        final accessibleStart = store.screws
            .where((s) => s.isOnBoard && !store.isScrewBlocked(s) && !store.isScrewLocked(s))
            .length;
        expect(accessibleStart, greaterThanOrEqualTo(2),
            reason: 'L$lvl only has $accessibleStart accessible starting screws');
      }
    });

    test('6 Vertical Tiers (1-500), 50-level milestones, Level 500 Boss, and compact Pause window work cleanly',
        () async {
      expect(LevelTier.values.length, 6);
      expect(LevelTier.easy.displayTitle, 'Beginner');
      expect(LevelTier.easy.startLevel, 1);
      expect(LevelTier.easy.endLevel, 50);
      expect(LevelTier.medium.displayTitle, 'Intermediate');
      expect(LevelTier.medium.startLevel, 51);
      expect(LevelTier.medium.endLevel, 120);
      expect(LevelTier.hard.displayTitle, 'Advanced');
      expect(LevelTier.hard.startLevel, 121);
      expect(LevelTier.hard.endLevel, 220);
      expect(LevelTier.expert.displayTitle, 'Expert');
      expect(LevelTier.expert.startLevel, 221);
      expect(LevelTier.expert.endLevel, 320);
      expect(LevelTier.master.displayTitle, 'Master');
      expect(LevelTier.master.startLevel, 321);
      expect(LevelTier.master.endLevel, 420);
      expect(LevelTier.legend.displayTitle, 'Legend');
      expect(LevelTier.legend.startLevel, 421);
      expect(LevelTier.legend.endLevel, 500);

      for (int m = 50; m <= 500; m += 50) {
        final meta = Campaign500Levels.metaFor(m);
        expect(meta.isMilestone50, isTrue);
        expect(meta.isBoss, isTrue);
      }

      final finale = LevelGenerator.generate(500);
      expect(finale.name, 'Grand Emperor 500');
      expect(finale.tier, LevelTier.legend);
      expect(finale.isBoss, isTrue);
      expect(finale.screws.length, 48);
      expect(finale.screws.map((s) => s.color).toSet().length, 8);

      final store = GameStore();
      await store.init();
      store.unlockAllLevelsForDebug();
      expect(store.highestLevel, 500);
      expect(store.isLevelUnlocked(500), isTrue);
      expect(store.isTierFullyUnlocked(LevelTier.legend), isTrue);

      store.loadLevel(250);
      final window = store.getUnlockedLevelsWindow(radius: 12);
      expect(window.length, 25);
      expect(window.contains(250), isTrue);
    });
  });

  group('500-Level UI Navigation & Rendering', () {
    testWidgets('LevelSelectScreen shows all 6 Vertical Tier Cards and jumps to Level 500 via Unlock sheet',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.unlockAllLevelsForDebug();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      expect(find.text('Levels'), findsOneWidget);
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('1 – 50'), findsOneWidget);
      expect(find.text('Intermediate'), findsOneWidget);
      expect(find.text('51 – 120'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
      expect(find.text('121 – 220'), findsOneWidget);
      expect(find.text('Expert'), findsOneWidget);
      expect(find.text('221 – 320'), findsOneWidget);

      await tester.scrollUntilVisible(find.byKey(const Key('tier_card_legend')), 250);
      expect(find.text('Master'), findsOneWidget);
      expect(find.text('321 – 420'), findsOneWidget);
      expect(find.text('Legend'), findsOneWidget);
      expect(find.text('421 – 500'), findsOneWidget);

      // Use top-right Unlock/Jump button -> Go to Level 500
      await tester.tap(find.byKey(const Key('levels_unlock_action_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('jump_to_level_btn')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('jump_level_input')), '500');
      await tester.tap(find.byKey(const Key('jump_level_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tier_header_legend')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('level_tile_500')),
        300,
      );
      expect(find.byKey(const Key('level_tile_500')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GameScreen renders milestone high levels (100, 200, 300, 400, 500) cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 100);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      for (final lvl in [100, 200, 300, 400, 500]) {
        store.loadLevel(lvl);
        await tester.pump();
        expect(find.text('LEVEL $lvl'), findsWidgets);
        expect(tester.takeException(), isNull, reason: 'L$lvl rendered with exception');
      }
      expect(find.text('Grand Emperor 500'), findsOneWidget);
    });
  });
}
