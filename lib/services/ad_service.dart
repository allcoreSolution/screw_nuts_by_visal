/// Ad provider hook.
///
/// By default the app uses a simulated 2-second "ad" dialog so every reward
/// flow works during development. To ship real ads (Android + iOS):
///   1. add `google_mobile_ads` to pubspec.yaml and put your AdMob App IDs in
///      AndroidManifest.xml and ios/Runner/Info.plist,
///   2. create a subclass of [AdService] that loads/shows a RewardedAd,
///      returns `true` from [isReal], and completes [showRewarded] with `true`
///      only when the user earned the reward,
///   3. assign it in main(): `AdService.instance = AdMobAdService();`
class AdService {
  AdService();

  static AdService instance = AdService();

  /// True when a real SDK is plugged in (the simulated dialog is skipped).
  bool get isReal => false;

  Future<void> init() async {}

  /// Shows a rewarded ad. Must return true only if the reward was earned.
  Future<bool> showRewarded({required String rewardLabel}) async => false;
}
