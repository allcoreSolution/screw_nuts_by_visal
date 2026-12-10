import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
  });

  group('Animated Hammer-Smash VFX', () {
    testWidgets('Hammer flies to target plate, winds up, smashes on impact frame, and exits cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);
      expect(store.hammerCount, 1);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      // Activate Hammer mode
      await tester.tap(find.byKey(const Key('booster_hammer')));
      await tester.pump();
      expect(store.activeBoosterMode, BoosterType.hammer);

      // Tap center of the top pink arrow plate (l2_pink_arrow at Offset(10, -4))
      final topPlate = store.plates.firstWhere((p) => p.spec.id == 'l2_pink_arrow');
      store.handleBoardTap(topPlate.position);
      await tester.pump(); // schedules overlay start
      await tester.pump(const Duration(milliseconds: 16)); // starts animation

      // During fly-in & wind-up: overlay visible, hammer deducted, plate still intact!
      expect(store.hammerCount, 0);
      expect(store.activeBoosterMode, isNull);
      expect(store.pendingSmashPlateId, 'l2_pink_arrow');
      expect(topPlate.state, PlatePhysicsState.fixed);
      expect(find.byKey(const Key('hammer_smash_overlay')), findsOneWidget);

      // Screws on pending smash plate cannot be unscrewed mid-swing
      final plateScrew = store.screws.firstWhere((s) => s.spec.plateId == 'l2_pink_arrow');
      expect(store.tapScrew(plateScrew), isFalse);

      // Mid wind-up (~260ms): still intact
      await tester.pump(const Duration(milliseconds: 260));
      expect(topPlate.state, PlatePhysicsState.fixed);
      expect(find.byKey(const Key('hammer_smash_overlay')), findsOneWidget);

      // Cross impact frame (~52% of 950ms = ~494ms -> advance +300ms to ~576ms)
      await tester.pump(const Duration(milliseconds: 300));
      expect(store.pendingSmashPlateId, isNull);
      expect(topPlate.state, PlatePhysicsState.smashed);
      expect(store.glassShards.isNotEmpty, isTrue);
      expect(plateScrew.isOnBoard, isFalse);

      // Finish exit (~950ms total -> advance +450ms)
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump();
      expect(find.byKey(const Key('hammer_smash_overlay')), findsNothing);
    });

    testWidgets('Disposing GameScreen mid-hammer-swing safely commits pending smash',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      store.activateHammerMode();
      final topPlate = store.plates.firstWhere((p) => p.spec.id == 'l2_pink_arrow');
      store.handleBoardTap(topPlate.position);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(store.pendingSmashPlateId, 'l2_pink_arrow');
      expect(topPlate.state, PlatePhysicsState.fixed);

      // Leave GameScreen before impact frame
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      await tester.pump();

      expect(store.pendingSmashPlateId, isNull);
      expect(topPlate.state, PlatePhysicsState.smashed);
    });
  });
}
