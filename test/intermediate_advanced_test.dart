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

  group('Intermediate (51-120) & Advanced (121-220) Artistic Levels', () {
    test('Intermediate showcase (51-60) has 10 unique handcrafted artistic levels with valid triplets', () {
      expect(LevelTier.medium.label, 'INTERMEDIATE');
      expect(LevelTier.medium.displayTitle, 'Intermediate');
      expect(LevelTier.medium.startLevel, 51);
      expect(LevelTier.medium.endLevel, 120);
      final names = <String>{};
      for (int lvl = 51; lvl <= 60; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.medium);
        expect(names.add(def.name), isTrue, reason: 'Duplicate Intermediate name ${def.name}');
        expect(def.screws.length, inInclusiveRange(18, 24), reason: 'L$lvl screw count');
        expect(def.screws.length % 3, 0);
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(5, 6));
      }
      // Verify Wood & Royal Gold materials appear in Intermediate showcase levels
      expect(
        LevelGenerator.generate(52).plates.any((p) => p.material == PlateMaterial.woodPlank),
        isTrue,
      );
      expect(
        LevelGenerator.generate(56).plates.any((p) => p.material == PlateMaterial.royalGold),
        isTrue,
      );
    });

    test('Advanced showcase (121-135) has 15 unique handcrafted artistic levels & Boss L220', () {
      expect(LevelTier.hard.label, 'ADVANCED');
      expect(LevelTier.hard.displayTitle, 'Advanced');
      expect(LevelTier.hard.startLevel, 121);
      expect(LevelTier.hard.endLevel, 220);
      final names = <String>{};
      for (int lvl = 121; lvl <= 135; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.hard);
        expect(names.add(def.name), isTrue, reason: 'Duplicate Advanced name ${def.name}');
        expect(def.screws.length, inInclusiveRange(24, 30), reason: 'L$lvl screw count');
        expect(def.screws.length % 3, 0);
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(6, 7));
      }
      expect(LevelGenerator.generate(135).name, 'Palace Crest');
      expect(LevelGenerator.generate(220).isBoss, isTrue);
    });

    test('New shapes (ring, petal, pillBar) hit-test accurately inside and outside', () {
      final ring = GlassPlate(
        spec: const PlateSpec(
          id: 'r',
          shape: PlateShapeType.ring,
          center: Offset.zero,
          size: Size(200, 200),
          layer: 0,
          color: PlatePalette.royalGold,
          arcThickness: 30,
        ),
      );
      expect(ring.containsWorldPoint(Offset.zero), isFalse); // hollow center
      expect(ring.containsWorldPoint(const Offset(85, 0)), isTrue); // inside ring band
      expect(ring.containsWorldPoint(const Offset(115, 0)), isFalse); // outside outer radius

      final petal = GlassPlate(
        spec: const PlateSpec(
          id: 'p',
          shape: PlateShapeType.petal,
          center: Offset.zero,
          size: Size(60, 100),
          layer: 0,
          color: PlatePalette.lotusPink,
        ),
      );
      expect(petal.containsWorldPoint(Offset.zero), isTrue);
      expect(petal.containsWorldPoint(const Offset(0, -40)), isTrue);
      expect(petal.containsWorldPoint(const Offset(45, 0)), isFalse);

      final pill = GlassPlate(
        spec: const PlateSpec(
          id: 'b',
          shape: PlateShapeType.pillBar,
          center: Offset.zero,
          size: Size(180, 30),
          layer: 0,
          color: PlatePalette.woodOak,
        ),
      );
      expect(pill.containsWorldPoint(const Offset(80, 0)), isTrue);
      expect(pill.containsWorldPoint(const Offset(0, 24)), isFalse);
    });

    test('Royal Palace theme unlocks at Level 20 milestone', () async {
      final store = GameStore();
      await store.init();
      expect(store.isThemeUnlocked(ThemeRegistry.royalPalace), isFalse);
      store.highestLevel = 20;
      expect(store.isThemeUnlocked(ThemeRegistry.royalPalace), isTrue);
    });
  });

  group('Intermediate & Advanced UI Rendering', () {
    testWidgets('LevelSelectScreen displays vertical Intermediate & Advanced cards and opens their grids',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.highestLevel = 220;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      // Tap Intermediate vertical card (51-120)
      await tester.tap(find.byKey(const Key('tier_card_medium')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_medium')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_51')), findsOneWidget);

      // Go back to vertical tier list and tap Advanced card (121-220)
      await tester.tap(find.byKey(const Key('levels_back_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tier_card_hard')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_hard')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_121')), findsOneWidget);
    });

    testWidgets('GameScreen renders Wood, Medallion, Dreamcatcher & Boss Crest cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 121);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();
      expect(find.text('Wooden IQ Wheel'), findsOneWidget);
      expect(find.text('ADVANCED'), findsWidgets);

      for (final lvl in [51, 55, 122, 125, 135, 220]) {
        store.loadLevel(lvl);
        await tester.pump();
        expect(find.text('LEVEL $lvl'), findsWidgets);
      }
      expect(find.text('ADVANCED BOSS'), findsOneWidget);
      expect(find.text('Palace Sovereign'), findsOneWidget);
    });
  });
}
