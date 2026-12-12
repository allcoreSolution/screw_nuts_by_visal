import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('Expert Tier (Levels 221-320) Artistic Levels', () {
    test('Expert showcase (221-240) has 20 unique handcrafted levels with strict 3x triplets & Boss L270/L320', () {
      expect(LevelTier.expert.label, 'EXPERT');
      expect(LevelTier.expert.startLevel, 221);
      expect(LevelTier.expert.endLevel, 320);
      final names = <String>{};
      for (int lvl = 221; lvl <= 240; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.expert, reason: 'L$lvl should be Expert');
        expect(names.add(def.name), isTrue, reason: 'Duplicate Expert name ${def.name}');
        expect(def.screws.length, inInclusiveRange(27, 33), reason: 'L$lvl screw count');
        expect(def.screws.length % 3, 0);
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(6, 7), reason: 'L$lvl color count');
      }
      expect(LevelGenerator.generate(221).name, 'Curved Wood Knot');
      expect(LevelGenerator.generate(222).name, 'Festive Diya');
      expect(LevelGenerator.generate(225).name, 'Flower Bouquet');
      expect(LevelGenerator.generate(228).name, 'Suspension Bridge');
      expect(LevelGenerator.generate(229).name, 'Leaning Tower');
      expect(LevelGenerator.generate(270).isBoss, isTrue);
      expect(LevelGenerator.generate(320).isBoss, isTrue);
    });

    test('Flower and Trapezoid shapes hit-test accurately inside and outside', () {
      final flower = GlassPlate(
        spec: const PlateSpec(
          id: 'fl',
          shape: PlateShapeType.flower,
          center: Offset.zero,
          size: Size(100, 100),
          layer: 0,
          color: PlatePalette.lotusPink,
        ),
      );
      expect(flower.containsWorldPoint(Offset.zero), isTrue);
      expect(flower.containsWorldPoint(const Offset(0, -40)), isTrue);
      expect(flower.containsWorldPoint(const Offset(65, 65)), isFalse);

      final trap = GlassPlate(
        spec: const PlateSpec(
          id: 'tr',
          shape: PlateShapeType.trapezoid,
          center: Offset.zero,
          size: Size(160, 120),
          layer: 0,
          color: PlatePalette.warmYellow,
        ),
      );
      expect(trap.containsWorldPoint(Offset.zero), isTrue);
      expect(trap.containsWorldPoint(const Offset(65, -50)), isTrue); // wide top
      expect(trap.containsWorldPoint(const Offset(65, 50)), isFalse); // narrow bottom
    });

    test('Festive Wood theme unlocks at Level 55 Expert Finale', () async {
      final store = GameStore();
      await store.init();
      expect(store.isThemeUnlocked(ThemeRegistry.festiveWood), isFalse);
      store.highestLevel = 55;
      expect(store.isThemeUnlocked(ThemeRegistry.festiveWood), isTrue);
    });
  });

  group('Expert Tier UI Rendering', () {
    testWidgets('LevelSelectScreen displays Expert vertical card and opens Levels 221-320 cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.highestLevel = 320;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const Key('tier_card_expert')),
        200,
      );
      await tester.tap(find.byKey(const Key('tier_card_expert')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tier_header_expert')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_221')), findsOneWidget);
    });

    testWidgets('GameScreen renders Diya, Wood Knot, Bouquet, Bridge, Tower & Expert Boss cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 221);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();
      expect(find.text('Curved Wood Knot'), findsOneWidget);
      expect(find.byKey(const Key('game_tier_badge_expert')), findsOneWidget);

      for (final lvl in [222, 225, 228, 229, 270, 320]) {
        store.loadLevel(lvl);
        await tester.pump();
        expect(find.text('LEVEL $lvl'), findsWidgets);
      }
      expect(find.text('EXPERT BOSS'), findsOneWidget);
      expect(find.text('Expert Monument'), findsOneWidget);
    });
  });
}
