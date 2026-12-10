import 'package:flutter/foundation.dart';
import '../models/game_models.dart';

/// In-app purchase hook.
///
/// The default [PurchaseService] is a development stand-in: it approves
/// purchases in debug/profile builds only, and REFUSES them in release builds,
/// so the shipped app can never hand out free coins by accident.
///
/// To ship real purchases (Google Play + App Store):
///   1. add `in_app_purchase` to pubspec.yaml,
///   2. create the product IDs from `ShopCatalog` (e.g. `coins_300`,
///      `bundle_beginner`) as consumables in Play Console and App Store Connect,
///   3. subclass [PurchaseService]; return true from [buy] only after the
///      store confirms (and ideally you verify) the purchase,
///   4. assign it in main(): `PurchaseService.instance = StorePurchaseService();`
class PurchaseService {
  PurchaseService();

  static PurchaseService instance = PurchaseService();

  bool get isReal => false;

  Future<void> init() async {}

  /// Returns true when the purchase succeeded and the goods may be credited.
  Future<bool> buy(ShopProduct product) async => !kReleaseMode;

  /// Restores non-consumable purchases. Returns how many were restored.
  Future<int> restore() async => 0;
}
