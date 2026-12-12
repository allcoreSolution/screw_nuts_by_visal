import 'package:flutter/material.dart';
import '../../levels/level_generator.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../screens/shop_screen.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import 'game_dialogs.dart';

/// Modal shown when tapping a locked level tile in Level Select.
/// Offers instant unlock via Rewarded Ad or Coins (with Shop shortcut if low on coins).
class UnlockLevelDialog extends StatelessWidget {
  final GameStore store;
  final int level;

  const UnlockLevelDialog({
    super.key,
    required this.store,
    required this.level,
  });

  /// Returns `true` if the level was unlocked, `false`/`null` if dismissed.
  static Future<bool?> show(
    BuildContext context, {
    required GameStore store,
    required int level,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => UnlockLevelDialog(store: store, level: level),
    );
  }

  @override
  Widget build(BuildContext context) {
    final def = LevelGenerator.generate(level);
    final tier = def.tier;
    final cost = LevelTierInfo.unlockCoinCostForLevel(level);
    final hasEnoughCoins = store.coins >= cost;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppTheme.outlineDark, width: 2.6),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tier Badge + Close button
              Row(
                children: [
                  const SizedBox(width: 28),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [tier.topColor, tier.bottomColor],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.outlineDark, width: 1.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(tier.icon, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                def.isBoss ? '${tier.label} BOSS' : '${tier.label} TIER',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  key: const Key('unlock_level_close_btn'),
                  onTap: () {
                    SoundService.instance.playButtonTap();
                    Navigator.of(context).pop(false);
                  },
                  child: const Icon(Icons.close_rounded, size: 28, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lock Emblem
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tier.topColor, tier.bottomColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.outlineDark, width: 2.6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.lock_open_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 10),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: OutlinedGameText(
                'UNLOCK LEVEL $level',
                fontSize: 21,
                fillColor: AppTheme.boosterYellowTop,
                strokeWidth: 3.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              def.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppTheme.outlineDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Clear level ${level - 1} to unlock level $level',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),

            // Option 1: Free Unlock via Rewarded Ad
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('unlock_level_ad_btn'),
                onPressed: () async {
                  SoundService.instance.playButtonTap();
                  final ok = await RewardedAdDialog.show(
                    context,
                    rewardLabel: 'Level $level',
                  );
                  if (ok == true) {
                    store.unlockLevelViaAd(level);
                    if (context.mounted) Navigator.of(context).pop(true);
                  }
                },
                icon: const Icon(Icons.ondemand_video_rounded, size: 22),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'FREE UNLOCK (AD)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.greenButtonTop,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.outlineDark, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Option 2: Unlock with Coins (or Shop shortcut)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: hasEnoughCoins
                    ? const Key('unlock_level_coins_btn')
                    : const Key('unlock_open_shop_btn'),
                onPressed: () {
                  SoundService.instance.playButtonTap();
                  if (hasEnoughCoins) {
                    if (store.unlockLevelWithCoins(level)) {
                      Navigator.of(context).pop(true);
                    }
                  } else {
                    Navigator.of(context).pop(false);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ShopScreen(store: store),
                      ),
                    );
                  }
                },
                icon: const CoinIcon(size: 22),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hasEnoughCoins
                        ? 'UNLOCK ($cost COINS)'
                        : 'NEED ${cost - store.coins} MORE • SHOP',
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      hasEnoughCoins ? AppTheme.blueButtonTop : AppTheme.boosterYellowBottom,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.outlineDark, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                SoundService.instance.playButtonTap();
                Navigator.of(context).pop(false);
              },
              child: const Text(
                'MAYBE LATER',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.black45,
                  fontSize: 13,
                ),
              ),
            ),
            const DeveloperCreditBadge(
              key: Key('unlock_level_developer_credit'),
              variant: DeveloperCreditVariant.subtle,
              padding: EdgeInsets.only(top: 2),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Modal shown when tapping the UNLOCK button on a Tier Header (e.g., Master or Legend).
/// Lets players either jump into the tier's first level via Ad, or unlock the entire tier with Coins.
class UnlockTierDialog extends StatelessWidget {
  final GameStore store;
  final LevelTier tier;

  const UnlockTierDialog({
    super.key,
    required this.store,
    required this.tier,
  });

  static Future<bool?> show(
    BuildContext context, {
    required GameStore store,
    required LevelTier tier,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => UnlockTierDialog(store: store, tier: tier),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entryUnlocked = store.isTierEntryUnlocked(tier);
    final fullCost = tier.fullTierUnlockCoins;
    final hasCoinsForFull = store.coins >= fullCost;
    final levelCount = tier.endLevel - tier.startLevel + 1;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppTheme.outlineDark, width: 2.6),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 28),
                Expanded(
                  child: Center(
                    child: Text(
                      tier == LevelTier.legend
                          ? 'LEVELS ${tier.startLevel}+'
                          : 'LEVELS ${tier.startLevel}-${tier.endLevel}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.black45,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    SoundService.instance.playButtonTap();
                    Navigator.of(context).pop(false);
                  },
                  child: const Icon(Icons.close_rounded, size: 28, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tier.topColor, tier.bottomColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.outlineDark, width: 2.8),
              ),
              child: Icon(tier.icon, color: Colors.white, size: 38),
            ),
            const SizedBox(height: 10),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: OutlinedGameText(
                'UNLOCK ${tier.label} TIER',
                fontSize: 21,
                fillColor: tier.topColor,
                strokeWidth: 3.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tier.tagline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),

            // Choice 1: Unlock tier entry (first level) free via Ad
            if (!entryUnlocked) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('unlock_tier_entry_ad_btn'),
                  onPressed: () async {
                    SoundService.instance.playButtonTap();
                    final ok = await RewardedAdDialog.show(
                      context,
                      rewardLabel: '${tier.label} Level ${tier.startLevel}',
                    );
                    if (ok == true) {
                      store.unlockTierEntry(tier, viaAd: true);
                      if (context.mounted) Navigator.of(context).pop(true);
                    }
                  },
                  icon: const Icon(Icons.ondemand_video_rounded, size: 22),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'START LEVEL ${tier.startLevel} (FREE AD)',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.greenButtonTop,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppTheme.outlineDark, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Choice 2: Unlock ALL levels in this tier at once with Coins
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: hasCoinsForFull
                    ? const Key('unlock_tier_full_coins_btn')
                    : const Key('unlock_tier_shop_btn'),
                onPressed: () {
                  SoundService.instance.playButtonTap();
                  if (hasCoinsForFull) {
                    if (store.unlockFullTierWithCoins(tier)) {
                      Navigator.of(context).pop(true);
                    }
                  } else {
                    Navigator.of(context).pop(false);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ShopScreen(store: store),
                      ),
                    );
                  }
                },
                icon: const CoinIcon(size: 22),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hasCoinsForFull
                        ? 'ALL $levelCount LEVELS ($fullCost COINS)'
                        : 'ALL $levelCount LEVELS • NEED ${fullCost - store.coins}',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      hasCoinsForFull ? tier.topColor : AppTheme.boosterYellowBottom,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.outlineDark, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                SoundService.instance.playButtonTap();
                Navigator.of(context).pop(false);
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.black45,
                  fontSize: 13,
                ),
              ),
            ),
            const DeveloperCreditBadge(
              key: Key('unlock_tier_developer_credit'),
              variant: DeveloperCreditVariant.subtle,
              padding: EdgeInsets.only(top: 2),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
