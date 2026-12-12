import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/app_theme.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/dialogs/game_dialogs.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:onscrewnuts/ui/widgets/box_celebration_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('Box Lid Cover, 3-Star Flight & 100% Celebration', () {
    test('unscrew.wav asset exists and is the replaced high-quality screw-select WAV clip', () {
      final file = File('assets/audio/unscrew.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(100000)); // ~195 KB real screw-select WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(() => SoundService.instance.playUnscrew(), returnsNormally);
    });

    test('screw_drop.wav asset exists and is the high-quality screw-drop WAV clip', () {
      final file = File('assets/audio/screw_drop.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(100000)); // ~195 KB real screw-drop WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(() => SoundService.instance.playScrewDrop(), returnsNormally);
    });

    test('button_tap.wav asset exists and is the replaced high-quality UI select WAV clip', () {
      final file = File('assets/audio/button_tap.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(100000)); // ~195 KB real UI click WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(() => SoundService.instance.playButtonTap(), returnsNormally);
    });

    test('broom.wav asset exists and triggers playBroom when sweeping waiting holes', () async {
      final file = File('assets/audio/broom.wav');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(150000)); // ~199 KB real brush sweep WAV
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');

      final store = GameStore();
      await store.init(overrideStartLevel: 1);
      SoundService.instance.soundEnabled = true;
      store.broomCount = 1;
      store.waitingHoles[0] = ScrewColor.blue;

      final before = SoundService.instance.broomPlayCount;
      expect(store.useBroom(), isTrue);
      expect(SoundService.instance.broomPlayCount, before + 1);
      expect(() => SoundService.instance.stopBroom(), returnsNormally);
    });

    test('level_win.mp3 asset exists and is the high-quality victory fanfare MP3 clip', () {
      final file = File('assets/audio/level_win.mp3');
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(150000)); // ~215 KB orchestral brass victory fanfare
      expect(bytes[0], 0xFF);
      expect(bytes[1] & 0xE0, 0xE0); // Valid MPEG audio frame sync
      expect(() => SoundService.instance.playLevelWin(), returnsNormally);
      expect(() => SoundService.instance.stopLevelWin(), returnsNormally);
    });

    test('All 11 SoundService audio assets exist on disk and init/play APIs run safely', () async {
      expect(SoundService.allAudioFiles.length, 11);
      for (final fileName in SoundService.allAudioFiles) {
        final f = File('assets/audio/$fileName');
        expect(f.existsSync(), isTrue, reason: 'Missing audio asset: assets/audio/$fileName');
        expect(f.lengthSync(), greaterThan(2000), reason: 'Empty audio asset: $fileName');
      }
      await SoundService.instance.init();
      expect(() => SoundService.instance.playButtonTap(), returnsNormally);
      expect(() => SoundService.instance.playUnscrew(), returnsNormally);
      expect(() => SoundService.instance.playScrewDrop(), returnsNormally);
      expect(() => SoundService.instance.playPop(), returnsNormally);
      expect(() => SoundService.instance.playBoxComplete(), returnsNormally);
      expect(() => SoundService.instance.playGlassDrop(), returnsNormally);
      expect(() => SoundService.instance.playGlassShatter(), returnsNormally);
      expect(() => SoundService.instance.playBlocked(), returnsNormally);
      expect(() => SoundService.instance.playDrill(), returnsNormally);
      expect(() => SoundService.instance.stopDrill(), returnsNormally);
      expect(() => SoundService.instance.playBroom(), returnsNormally);
      expect(() => SoundService.instance.stopBroom(), returnsNormally);
      expect(() => SoundService.instance.playLevelWin(), returnsNormally);
      expect(() => SoundService.instance.stopLevelWin(), returnsNormally);
    });

    test('Winning sound triggers on EVERY level completion (consecutive levels, replay, Hammer & Broom)',
        () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);
      SoundService.instance.soundEnabled = true;

      void clearCurrentLevelViaScrews() {
        int guard = 0;
        while (store.status == LevelStatus.playing && guard < 180) {
          guard++;
          final activeColors = store.toolboxes
              .where((b) => b.canAcceptScrew && b.color != null)
              .map((b) => b.color!)
              .toSet();
          final match = store.screws.where(
            (s) => s.isOnBoard && !store.isScrewBlocked(s) && activeColors.contains(s.spec.color),
          );
          if (match.isNotEmpty) {
            store.tapScrew(match.first);
          } else {
            store.tick(0.05);
          }
        }
        expect(store.status, LevelStatus.won);
      }

      // 1. Level 1 completion -> +1 win sound
      final beforeL1 = SoundService.instance.winPlayCount;
      clearCurrentLevelViaScrews();
      expect(SoundService.instance.winPlayCount, beforeL1 + 1);

      // 2. Next Level (Level 2) completion -> +1 win sound
      store.nextLevel();
      clearCurrentLevelViaScrews();
      expect(SoundService.instance.winPlayCount, beforeL1 + 2);

      // 3. Replay already-cleared Level 1 -> +1 win sound
      store.loadLevel(1);
      clearCurrentLevelViaScrews();
      expect(SoundService.instance.winPlayCount, beforeL1 + 3);

      // 4. Win via Broom sweep clearing last waiting-hole screw -> +1 win sound
      store.loadLevel(1);
      store.broomCount = 2;
      for (final s in store.screws) {
        s.state = ScrewState.collected;
      }
      store.waitingHoles[0] = ScrewColor.blue;
      expect(store.useBroom(), isTrue);
      expect(store.status, LevelStatus.won);
      expect(SoundService.instance.winPlayCount, beforeL1 + 4);

      // 5. Win via Hammer smash clearing last plate -> +1 win sound
      store.loadLevel(1);
      store.hammerCount = 2;
      final lastPlate = store.plates.last;
      for (final s in store.screws) {
        if (s.spec.plateId != lastPlate.spec.id) {
          s.state = ScrewState.collected;
        }
      }
      store.pendingSmashPlateId = lastPlate.spec.id;
      store.commitPendingHammerSmash();
      expect(store.status, LevelStatus.won);
      expect(SoundService.instance.winPlayCount, beforeL1 + 5);
    });

    test('ToolboxLidCover 3-star triangle pop-in and StarBurstFlight lift-off curves behave accurately', () {
      // Beat 1: Lid starts open at 0 and fully snaps closed by 0.30
      expect(ToolboxLidCover.lidCloseFraction(0.0), 0.0);
      expect(ToolboxLidCover.lidCloseFraction(0.30), greaterThanOrEqualTo(0.99));
      expect(ToolboxLidCover.sealFlash(0.0), 0.0);
      expect(ToolboxLidCover.sealFlash(0.35), greaterThan(0.8));
      expect(ToolboxLidCover.sealFlash(0.80), 0.0);

      // Beat 2: 3 stars pop onto the closed box lid in triangle formation (0.31..0.65)
      for (int i = 0; i < 3; i++) {
        expect(ToolboxLidCover.lidStarScale(i, 0.20), 0.0, reason: 'Star $i hidden before lid seals');
        expect(ToolboxLidCover.lidStarScale(i, 0.58), greaterThan(0.8),
            reason: 'Star $i visibly sitting on closed lid');
        expect(ToolboxLidCover.lidStarScale(i, 0.65), 0.0,
            reason: 'Star $i handed off to FlyingStarsOverlay at 0.65');
      }

      // Beat 3: 3-star flight starts seamlessly at exact triangle lid origins and lands on Star Badge
      const start = Offset(120, 140);
      const target = Offset(350, 44);
      final flight = StarBurstFlight(
        id: 1,
        startPos: start,
        boxSize: const Size(84, 78),
        targetPos: target,
        targetPercent: 33,
      );

      for (int i = 0; i < 3; i++) {
        final origin = flight.starOrigin(i);
        expect((flight.starPosition(i, 0.0) - origin).distance, lessThan(0.01),
            reason: 'Star $i must start at exact lid triangle anchor');

        final liftPos = flight.starPosition(i, 0.20);
        expect(liftPos.dy, lessThan(origin.dy), reason: 'Star $i should lift upward from lid');

        final endPos = flight.starPosition(i, 1.0);
        expect((endPos - target).distance, lessThan(0.5),
            reason: 'Star $i should land on Star Badge center');
      }
    });

    test('Filling 3 screws seals toolbox lid, emits BoxCompleteEvent, and slides in new box from left',
        () async {
      final store = GameStore();
      // Level 2 has 4 color boxes so completing the first box slides in a fresh box from the left
      await store.init(overrideStartLevel: 2);

      // Initial staggered conveyor slide-in on level load
      expect(store.toolboxes[0].isArriving, isTrue);
      expect(store.toolboxes[1].isArriving, isTrue);
      for (int i = 0; i < 24; i++) {
        store.tick(0.03);
      }
      expect(store.toolboxes[0].isArriving, isFalse);
      expect(store.toolboxes[1].isArriving, isFalse);

      // Clear unblocked screws until one active toolbox fills all 3 slots
      ToolboxSlot? completingBox;
      int guard = 0;
      while (completingBox == null && guard < 30) {
        guard++;
        final activeColors = store.toolboxes
            .where((b) => b.canAcceptScrew && b.color != null)
            .map((b) => b.color!)
            .toSet();
        final match = store.screws.where(
          (s) => s.isOnBoard && !store.isScrewBlocked(s) && activeColors.contains(s.spec.color),
        );
        if (match.isNotEmpty) {
          expect(store.tapScrew(match.first), isTrue);
        } else {
          final anyOpen = store.screws.where((s) => s.isOnBoard && !store.isScrewBlocked(s));
          expect(store.tapScrew(anyOpen.first), isTrue);
        }
        for (final b in store.toolboxes) {
          if (b.isCompleting) {
            completingBox = b;
            break;
          }
        }
      }

      expect(completingBox, isNotNull);
      final firstBox = completingBox!;
      final boxColor = firstBox.color!;
      expect(firstBox.isCompleting, isTrue);
      expect(firstBox.lidSealed, isFalse);
      expect(firstBox.starBurstFired, isFalse);
      expect(store.pendingBoxStarEvents, isEmpty);

      // Beat 1 -> 2: Advance past lid seal (0.30) -> lid seals & 3 stars pop ON lid, not flying yet!
      for (int i = 0; i < 12; i++) {
        store.tick(0.03);
      }
      expect(firstBox.lidSealed, isTrue);
      expect(firstBox.starBurstFired, isFalse);
      expect(store.pendingBoxStarEvents, isEmpty);

      // Beat 3: Advance past 0.65 hand-off -> 3 triangle stars lift off & emit BoxCompleteEvent!
      for (int i = 0; i < 14; i++) {
        store.tick(0.03);
      }
      expect(firstBox.starBurstFired, isTrue);
      final events = store.consumeBoxStarEvents();
      expect(events.length, 1);
      expect(events.first.slotIndex, firstBox.index);
      expect(events.first.color, boxColor);
      expect(events.first.targetPercent, greaterThan(0));

      // Beat 4 -> 5: Advance past exit (1.00) -> old filled box vanishes & new box slides in from left!
      for (int i = 0; i < 15; i++) {
        store.tick(0.03);
        if (!firstBox.isCompleting) break;
      }
      expect(firstBox.isCompleting, isFalse);
      expect(firstBox.color, isNotNull);
      expect(firstBox.isArriving, isTrue);
      expect(firstBox.arrivalProgress, lessThan(1.0));

      // Let new box finish sliding in from left conveyor (~0.38s) and trigger waiting-hole auto-pull
      for (int i = 0; i < 18; i++) {
        store.tick(0.03);
      }
      expect(firstBox.isArriving, isFalse);
      expect(firstBox.arrivalProgress, 1.0);
      expect(firstBox.arrivalAutoPulled, isTrue);
    });

    testWidgets('Completing a 3-screw box renders lid cover, launches 3 flying stars, and updates Star Badge',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      expect(find.byKey(const Key('star_progress_badge')), findsOneWidget);
      expect(find.text('0%'), findsWidgets);

      // Fill 3 screws into one active toolbox cleanly
      ToolboxSlot? completingBox;
      int guard = 0;
      while (completingBox == null && guard < 30) {
        guard++;
        final activeColors = store.toolboxes
            .where((b) => b.canAcceptScrew && b.color != null)
            .map((b) => b.color!)
            .toSet();
        final match = store.screws.where(
          (s) => s.isOnBoard && !store.isScrewBlocked(s) && activeColors.contains(s.spec.color),
        );
        if (match.isNotEmpty) {
          store.tapScrew(match.first);
        } else {
          final anyOpen = store.screws.where((s) => s.isOnBoard && !store.isScrewBlocked(s));
          store.tapScrew(anyOpen.first);
        }
        for (final b in store.toolboxes) {
          if (b.isCompleting) {
            completingBox = b;
            break;
          }
        }
      }
      expect(completingBox, isNotNull);
      final firstBox = completingBox!;

      // Lid cover immediately mounts over the full box
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byKey(Key('toolbox_lid_${firstBox.index}')), findsOneWidget);

      // Mid-phase (~480ms): Lid is sealed and 3 stars are popping on the box lid before lift-off
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 35));
      }
      expect(find.byKey(Key('toolbox_lid_${firstBox.index}')), findsOneWidget);

      // Advance past 0.68 hand-off (~800ms total) -> 3 flying stars overlay launches!
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 35));
      }
      expect(find.byKey(const Key('flying_stars_overlay')), findsOneWidget);

      // Let all 3 stars finish flying and land in the Star Progress Badge
      for (int i = 0; i < 36; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(find.byKey(const Key('flying_stars_overlay')), findsNothing);
      expect(find.text('${store.progressPercent}%'), findsWidgets);
    });

    testWidgets('100% level completion plays celebration overlay before opening LevelWinDialog',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      // Clear all screws on Level 1 (9 screws across 3 colors)
      int safety = 0;
      while (store.status == LevelStatus.playing && safety < 80) {
        safety++;
        final activeColors = store.toolboxes
            .where((b) => b.canAcceptScrew && b.color != null)
            .map((b) => b.color!)
            .toSet();
        final match = store.screws.where(
          (s) => s.isOnBoard && !store.isScrewBlocked(s) && activeColors.contains(s.spec.color),
        );
        if (match.isNotEmpty) {
          store.tapScrew(match.first);
        } else {
          // Wait for completing box to swap to the next color
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      expect(store.status, LevelStatus.won);
      expect(store.progressPercent, 100);

      // Celebration overlay mounts with 100% COMPLETE! banner before LevelWinDialog
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const Key('level_complete_celebration_overlay')), findsOneWidget);
      expect(find.text('100% COMPLETE!'), findsWidgets);

      // After celebration finishes (~1.55s), LevelWinDialog opens cleanly
      for (int i = 0; i < 42; i++) {
        await tester.pump(const Duration(milliseconds: 45));
      }
      expect(find.byKey(const Key('level_complete_celebration_overlay')), findsNothing);
      expect(find.byType(LevelWinDialog), findsOneWidget);
      expect(find.byKey(const Key('level_win_card')), findsOneWidget);
      expect(find.byKey(const Key('win_stars_arch')), findsOneWidget);
      expect(find.byKey(const Key('win_double_coins_btn')), findsOneWidget);
      expect(find.byKey(const Key('win_next_level_btn')), findsOneWidget);
      expect(find.byKey(const Key('win_developer_credit')), findsOneWidget);
      expect(find.text('LEVEL 1 CLEARED!'), findsWidgets);
    });
  });
}
