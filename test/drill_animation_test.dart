import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/widgets/drill_hole_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
  });

  group('Animated Drill-Hole VFX', () {
    test('drill.wav asset exists and is the replaced high-quality WAV clip', () {
      final file = File('assets/audio/drill.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(100000)); // ~147 KB real drill WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
    });

    test('holeCarveScale stays hidden during fly-up, expands while drilling, settles at 1.0', () {
      expect(DrillHoleOverlay.holeCarveScale(0.0), 0.0);
      expect(DrillHoleOverlay.holeCarveScale(0.10), 0.0);
      expect(DrillHoleOverlay.holeCarveScale(0.50), greaterThan(0.5));
      expect(DrillHoleOverlay.holeCarveScale(0.75), closeTo(1.14, 0.02));
      expect(DrillHoleOverlay.holeCarveScale(0.92), 1.0);
      expect(DrillHoleOverlay.holeCarveScale(1.0), 1.0);
    });

    testWidgets('Tapping Drill animates DrillHoleOverlay for 6th and 7th waiting holes cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);
      store.drillCount = 2;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      expect(store.waitingHoles.length, 5);
      expect(find.byKey(const Key('drill_hole_overlay')), findsNothing);

      // 1st Drill (5 -> 6)
      await tester.tap(find.byKey(const Key('booster_drill')));
      await tester.pump(); // triggers useDrill + schedules postFrameCallback
      await tester.pump(const Duration(milliseconds: 16)); // starts animation

      expect(store.waitingHoles.length, 6);
      expect(store.drillingHoleIndex, 5);
      expect(find.byKey(const Key('drill_hole_overlay')), findsOneWidget);

      // Mid-animation frames (fly-up, active drilling whir, pop beat)
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const Key('drill_hole_overlay')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 950));
      expect(find.byKey(const Key('drill_hole_overlay')), findsOneWidget);

      // Complete animation (~1700ms total synced to drill.wav)
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.byKey(const Key('drill_hole_overlay')), findsNothing);
      expect(store.drillingHoleIndex, isNull);

      // 2nd Drill (6 -> 7)
      await tester.tap(find.byKey(const Key('booster_drill')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(store.waitingHoles.length, 7);
      expect(store.drillingHoleIndex, 6);
      expect(find.byKey(const Key('drill_hole_overlay')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump();
      expect(find.byKey(const Key('drill_hole_overlay')), findsNothing);
      expect(store.drillingHoleIndex, isNull);
    });

    testWidgets('Disposing GameScreen mid-drill clears drillingHoleIndex safely',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);
      store.drillCount = 1;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      await tester.tap(find.byKey(const Key('booster_drill')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(store.drillingHoleIndex, 5);

      // Navigate away / unmount mid-animation
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      await tester.pump();
      expect(store.drillingHoleIndex, isNull);
    });
  });
}
