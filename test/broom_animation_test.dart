import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/app_theme.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/widgets/broom_sweep_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
  });

  group('Animated Broom/Brush Sweep VFX', () {
    test('broom.wav asset exists and is the replaced high-quality WAV clip', () {
      final file = File('assets/audio/broom.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(150000)); // ~200 KB real broom WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
    });

    test('isHoleSwept and holeScrewScale progressively clear holes left to right', () {
      expect(BroomSweepOverlay.isHoleSwept(0, 5, 0.05), isFalse);
      expect(BroomSweepOverlay.isHoleSwept(0, 5, 0.15), isTrue);
      expect(BroomSweepOverlay.isHoleSwept(4, 5, 0.15), isFalse);
      expect(BroomSweepOverlay.isHoleSwept(4, 5, 0.36), isTrue);

      expect(BroomSweepOverlay.holeScrewScale(0, 5, 0.05), 1.0);
      expect(BroomSweepOverlay.holeScrewScale(0, 5, 0.20), 0.0);
    });

    testWidgets('Tapping Broom mounts BroomSweepOverlay, sweeps waiting holes, and unmounts cleanly',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);
      expect(store.broomCount, 1);

      // Put 3 screws into waiting holes so Broom has screws to sweep
      store.waitingHoles[0] = ScrewColor.blue;
      store.waitingHoles[1] = ScrewColor.green;
      store.waitingHoles[2] = ScrewColor.orange;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      expect(find.byKey(const Key('broom_sweep_overlay')), findsNothing);

      await tester.tap(find.byKey(const Key('booster_broom')));
      await tester.pump(); // triggers useBroom + schedules postFrameCallback
      await tester.pump(const Duration(milliseconds: 16)); // starts sweep

      expect(store.broomCount, 0);
      expect(store.waitingHoles.every((c) => c == null), isTrue);
      expect(store.sweepingHolesSnapshot, isNotNull);
      expect(find.byKey(const Key('broom_sweep_overlay')), findsOneWidget);

      // Mid-sweep frames (Pass 1, Pass 2, Pass 3)
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('broom_sweep_overlay')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.byKey(const Key('broom_sweep_overlay')), findsOneWidget);

      // Finish 2250ms animation cleanly
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byKey(const Key('broom_sweep_overlay')), findsNothing);
      expect(store.sweepingHolesSnapshot, isNull);
    });

    testWidgets('Disposing GameScreen mid-broom-sweep clears snapshot safely',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 2);
      store.waitingHoles[0] = ScrewColor.purple;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      await tester.tap(find.byKey(const Key('booster_broom')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(store.sweepingHolesSnapshot, isNotNull);

      // Leave screen mid-sweep
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      await tester.pump();
      expect(store.sweepingHolesSnapshot, isNull);
    });
  });
}
