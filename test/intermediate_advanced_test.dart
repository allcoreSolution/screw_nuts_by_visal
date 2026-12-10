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

  group('Intermediate (11-20) & Advanced (21-35) Artistic Levels', () {
    test('Intermediate tier (11-20) has 10 unique handcrafted artistic levels with valid triplets', () {
      expect(LevelTier.medium.label, 'INTERMEDIATE');
      final names = <String>{};
      for (int lvl = 11; lvl <= 20; lvl++) {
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
        LevelGenerator.generate(12).plates.any((p) => p.material == PlateMaterial.woodPlank),
        isTrue,
      );
      expect(
        LevelGenerator.generate(16).plates.any((p) => p.material == PlateMaterial.royalGold),
        isTrue,
      );
    });

    test('Advanced tier (21-35) has 15 unique handcrafted artistic levels ending with Boss L35', () {
      expect(LevelTier.hard.label, 'ADVANCED');
      final names = <String>{};
      for (int lvl = 21; lvl <= 35; lvl++) {
        final def = LevelGenerator.generate(lvl);
        expect(def.tier, LevelTier.hard);
        expect(names.add(def.name), isTrue, reason: 'Duplicate Advanced name ${def.name}');
        expect(def.screws.length, inInclusiveRange(24, 30), reason: 'L$lvl screw count');
        expect(def.screws.length % 3, 0);
        final colors = def.screws.map((s) => s.color).toSet();
        expect(colors.length, inInclusiveRange(6, 7));
      }
      expect(LevelGenerator.generate(35).isBoss, isTrue);
      expect(LevelGenerator.generate(35).name, 'Palace Crest');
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
    testWidgets('LevelSelectScreen displays INTERMEDIATE & ADVANCED tabs and filters cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init();
      store.highestLevel = 35;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: LevelSelectScreen(store: store)));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('tier_tab_medium')));
      await tester.tap(find.byKey(const Key('tier_tab_medium')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_medium')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_11')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_20')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('tier_tab_hard')));
      await tester.tap(find.byKey(const Key('tier_tab_hard')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tier_header_hard')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_21')), findsOneWidget);
      expect(find.byKey(const Key('level_tile_35')), findsOneWidget);
    });

    testWidgets('GameScreen renders Wood, Medallion, Dreamcatcher & Boss Crest cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 21);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();
      expect(find.text('Wooden IQ Wheel'), findsOneWidget);
      expect(find.text('ADVANCED'), findsWidgets);

      for (final lvl in [11, 15, 22, 23, 24, 25, 26, 35]) {
        store.loadLevel(lvl);
        await tester.pump();
        expect(find.text('LEVEL $lvl'), findsWidgets);
      }
      expect(find.text('ADVANCED BOSS'), findsOneWidget);
      expect(find.text('Palace Crest'), findsOneWidget);
    });
  });
}
