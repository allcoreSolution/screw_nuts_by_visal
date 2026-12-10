import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/models/game_models.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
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
    test('ToolboxLidCover and StarBurstFlight curves behave accurately', () {
      // Lid starts open at 0 and fully snaps closed by 0.42
      expect(ToolboxLidCover.lidCloseFraction(0.0), 0.0);
      expect(ToolboxLidCover.lidCloseFraction(0.42), greaterThanOrEqualTo(0.99));
      expect(ToolboxLidCover.sealFlash(0.0), 0.0);
      expect(ToolboxLidCover.sealFlash(0.50), greaterThan(0.8));
      expect(ToolboxLidCover.sealFlash(0.90), 0.0);

      // 3-star flight starts above box and finishes cleanly at target badge center
      const start = Offset(120, 140);
      const target = Offset(350, 44);
      final flight = StarBurstFlight(
        id: 1,
        startPos: start,
        targetPos: target,
        targetPercent: 33,
      );

      for (int i = 0; i < 3; i++) {
        final popPos = flight.starPosition(i, 0.24);
        expect(popPos.dy, lessThan(start.dy), reason: 'Star $i should rise above box');

        final endPos = flight.starPosition(i, 1.0);
        expect((endPos - target).distance, lessThan(0.5),
            reason: 'Star $i should land on Star Badge center');
      }
    });

    test('Filling 3 screws seals toolbox lid and emits BoxCompleteEvent', () async {
      final store = GameStore();
      await store.init(overrideStartLevel: 1);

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
      expect(firstBox.starBurstFired, isFalse);
      expect(store.pendingBoxStarEvents, isEmpty);

      // Advance physics ticks past lid seal (completionProgress >= 0.42)
      for (int i = 0; i < 12; i++) {
        store.tick(0.03);
      }

      expect(firstBox.starBurstFired, isTrue);
      final events = store.consumeBoxStarEvents();
      expect(events.length, 1);
      expect(events.first.slotIndex, firstBox.index);
      expect(events.first.color, boxColor);
      expect(events.first.targetPercent, greaterThan(0));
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

      // Advance past lid seal (~300ms) -> 3 flying stars overlay launches!
      for (int i = 0; i < 12; i++) {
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
      expect(find.text('LEVEL 1 CLEARED!'), findsWidgets);
    });
  });
}
