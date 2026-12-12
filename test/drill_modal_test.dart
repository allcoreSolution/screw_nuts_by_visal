import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onscrewnuts/services/sound_service.dart';
import 'package:onscrewnuts/state/game_store.dart';
import 'package:onscrewnuts/theme/theme_pack.dart';
import 'package:onscrewnuts/ui/screens/game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.testSilentMode = true;
    ThemeRegistry.setActive(ThemeRegistry.classic);
  });

  group('Drill Booster Popup Modal', () {
    testWidgets('Tapping Drill with 0 count opens upgraded DRILL + Beginner Bundle modal and supports coin purchase',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 3);
      store.drillCount = 0;
      store.coins = 100;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      // Tap bottom Drill booster button
      await tester.tap(find.byKey(const Key('booster_drill')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      // Verify full upgraded Drill modal elements
      expect(find.byKey(const Key('booster_modal_card_drill')), findsOneWidget);
      expect(find.byKey(const Key('booster_modal_coins_pill')), findsOneWidget);
      expect(find.byKey(const Key('booster_preview_drill')), findsOneWidget);
      expect(find.text('DRILL'), findsOneWidget);
      expect(find.text('Add a hole'), findsOneWidget);
      expect(find.text('FREE'), findsWidgets);
      expect(find.text('AD'), findsWidgets);
      expect(find.text('100'), findsWidgets);

      // Verify upgraded Beginner Bundle promo card
      expect(find.byKey(const Key('beginner_bundle_promo_card')), findsOneWidget);
      expect(find.text('BEGINNER BUNDLE'), findsWidgets);
      expect(find.text('LIMITED\nOFFER'), findsOneWidget);
      expect(find.text('300'), findsWidgets);
      expect(find.text('₹100.00'), findsWidgets);
      expect(find.byKey(const Key('booster_developer_credit')), findsOneWidget);

      // Tap 100 Coins button -> purchases +1 Drill and closes modal cleanly
      await tester.tap(find.byKey(const Key('booster_buy_coins_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(store.drillCount, 1);
      expect(store.coins, 0);
      expect(find.byKey(const Key('booster_modal_card_drill')), findsNothing);
    });

    testWidgets('Tapping Hammer with 0 count opens upgraded HAMMER ("Break a glass") + Beginner Bundle modal',
        (WidgetTester tester) async {
      final store = GameStore();
      await store.init(overrideStartLevel: 3);
      store.hammerCount = 0;
      store.coins = 100;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MaterialApp(home: GameScreen(store: store)));
      await tester.pump();

      await tester.tap(find.byKey(const Key('booster_hammer')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.byKey(const Key('booster_modal_card_hammer')), findsOneWidget);
      expect(find.byKey(const Key('booster_preview_hammer')), findsOneWidget);
      expect(find.text('HAMMER'), findsOneWidget);
      expect(find.text('Break a glass'), findsOneWidget);
      expect(find.text('FREE'), findsWidgets);
      expect(find.text('AD'), findsWidgets);
      expect(find.text('100'), findsWidgets);
      expect(find.byKey(const Key('beginner_bundle_promo_card')), findsOneWidget);

      await tester.tap(find.byKey(const Key('booster_buy_coins_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(store.hammerCount, 1);
      expect(store.coins, 0);
      expect(find.byKey(const Key('booster_modal_card_hammer')), findsNothing);
    });
  });
}
