import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';

/// Simulated Rewarded Ad dialog (swappable 1-for-1 with Google Mobile Ads RewardedAd).
class RewardedAdDialog extends StatefulWidget {
  final String rewardLabel;
  const RewardedAdDialog({super.key, required this.rewardLabel});

  static Future<bool?> show(BuildContext context, {required String rewardLabel}) {
    // A real ad SDK (see AdService) shows its own full-screen ad.
    if (AdService.instance.isReal) {
      return AdService.instance.showRewarded(rewardLabel: rewardLabel);
    }
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RewardedAdDialog(rewardLabel: rewardLabel),
    );
  }

  @override
  State<RewardedAdDialog> createState() => _RewardedAdDialogState();
}

class _RewardedAdDialogState extends State<RewardedAdDialog> {
  int _remaining = 2;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1F242D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ondemand_video_rounded, color: AppTheme.coinGold, size: 52),
            const SizedBox(height: 12),
            const Text(
              'REWARDED AD',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unlocking ${widget.rewardLabel} in ${_remaining}s...',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              color: AppTheme.greenButtonTop,
              backgroundColor: Colors.white24,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pause & Settings Dialog (Resume, Restart, Sound/Haptics, Level Picker).
class PauseSettingsDialog extends StatelessWidget {
  final GameStore store;

  const PauseSettingsDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      builder: (_) => PauseSettingsDialog(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const OnScrewNutsLogo(
                      key: Key('pause_app_logo'),
                      size: 36,
                      showShadow: false,
                    ),
                    const Expanded(
                      child: Text(
                        'PAUSED',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.outlineDark,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        SoundService.instance.playButtonTap();
                        Navigator.of(context).pop();
                      },
                      child: const Icon(Icons.close_rounded, size: 28, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: store.soundEnabled,
                  onChanged: (v) {
                    store.toggleSound(v);
                    SoundService.instance.playButtonTap();
                  },
                  title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.w700)),
                  secondary: const Icon(Icons.volume_up_rounded, color: AppTheme.outlineDark),
                  activeThumbColor: AppTheme.greenButtonTop,
                ),
                SwitchListTile(
                  value: store.hapticsEnabled,
                  onChanged: (v) {
                    store.toggleHaptics(v);
                    SoundService.instance.playButtonTap();
                  },
                  title: const Text('Vibration', style: TextStyle(fontWeight: FontWeight.w700)),
                  secondary: const Icon(Icons.vibration_rounded, color: AppTheme.outlineDark),
                  activeThumbColor: AppTheme.greenButtonTop,
                ),
                const SizedBox(height: 8),
                // Quick Level Selector Strip (all unlocked levels)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'SELECT LEVEL (${store.currentLevel} • ${store.levelDef.tier.label})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.black54,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: Builder(
                    builder: (_) {
                      final unlockedLevels = store.getUnlockedLevelsWindow(radius: 12);
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: unlockedLevels.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final lvl = unlockedLevels[idx];
                          final active = lvl == store.currentLevel;
                          final lvlTier = LevelTierInfo.forLevel(lvl);
                          return GestureDetector(
                            onTap: () {
                              SoundService.instance.playButtonTap();
                              store.loadLevel(lvl);
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              width: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppTheme.boosterYellowTop
                                    : lvlTier.topColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active
                                      ? AppTheme.boosterYellowBorder
                                      : lvlTier.bottomColor.withValues(alpha: 0.55),
                                  width: 1.8,
                                ),
                              ),
                              child: Text(
                                '$lvl',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.outlineDark,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('home_button'),
                    onPressed: () {
                      SoundService.instance.playButtonTap();
                      final nav = Navigator.of(context);
                      nav.pop(); // close dialog
                      nav.popUntil((r) => r.isFirst); // back to main menu
                    },
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('HOME'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.outlineDark,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          SoundService.instance.playButtonTap();
                          store.restartLevel();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('RESTART'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.blueButtonTop,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          SoundService.instance.playButtonTap();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('RESUME'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.greenButtonTop,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const DeveloperCreditBadge(
                  key: Key('pause_developer_credit'),
                  variant: DeveloperCreditVariant.subtle,
                  padding: EdgeInsets.only(top: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Level Win Celebration Dialog
class LevelWinDialog extends StatelessWidget {
  final GameStore store;

  const LevelWinDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LevelWinDialog(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reward = store.levelDef.rewardCoins;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star_rounded,
                  size: i == 1 ? 78 : 58,
                  color: i < store.lastStars ? AppTheme.coinGold : Colors.black12,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    store.levelDef.tier.topColor,
                    store.levelDef.tier.bottomColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.outlineDark, width: 1.6),
              ),
              child: Text(
                '${store.levelDef.tier.label} • ${store.levelDef.name.toUpperCase()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(height: 6),
            OutlinedGameText(
              'LEVEL ${store.currentLevel} CLEARED!',
              fontSize: 22,
              fillColor: AppTheme.boosterYellowTop,
              strokeColor: AppTheme.outlineDark,
            ),
            if (store.lastLevelClearedTier) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      store.levelDef.tier.topColor,
                      store.levelDef.tier.bottomColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.coinGold, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      '${store.levelDef.tier.label} TIER COMPLETE!',
                      style: const TextStyle(
                        color: AppTheme.coinGold,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      store.levelDef.tier == LevelTier.master ||
                              store.levelDef.tier == LevelTier.legend
                          ? '+${store.lastTierBonus} Bonus Coins & +1 Free Hammer!'
                          : '+${store.lastTierBonus} Tier Bonus Coins!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.boardCreamBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CoinIcon(size: 28),
                  const SizedBox(width: 8),
                  Text(
                    '+$reward COINS',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.outlineDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  SoundService.instance.playButtonTap();
                  final ok = await RewardedAdDialog.show(
                    context,
                    rewardLabel: '2X Coins (+$reward)',
                  );
                  if (ok == true) {
                    store.claimDoubleWinBonus();
                  }
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    store.nextLevel();
                  }
                },
                icon: const Icon(Icons.ondemand_video_rounded),
                label: Text('2X COINS (+${reward * 2}) AD'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.blueButtonTop,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  SoundService.instance.playButtonTap();
                  Navigator.of(context).pop();
                  store.nextLevel();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.greenButtonTop,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'NEXT LEVEL',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const DeveloperCreditBadge(
              key: Key('win_developer_credit'),
              variant: DeveloperCreditVariant.subtle,
              padding: EdgeInsets.only(top: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Level Failed / Out of Holes Dialog with Revive Options
class LevelFailedDialog extends StatelessWidget {
  final GameStore store;

  const LevelFailedDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LevelFailedDialog(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 68),
            const SizedBox(height: 8),
            const Text(
              'NO HOLES LEFT!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.outlineDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Clear waiting holes to continue playing or retry the level.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  SoundService.instance.playButtonTap();
                  final ok = await RewardedAdDialog.show(
                    context,
                    rewardLabel: 'Clear Waiting Holes',
                  );
                  if (ok == true) {
                    store.reviveLevel(viaAd: true);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.ondemand_video_rounded),
                label: const Text('FREE REVIVE (AD)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.greenButtonTop,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (store.coins >= 100) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    SoundService.instance.playButtonTap();
                    store.reviveLevel(viaAd: false);
                    Navigator.of(context).pop();
                  },
                  icon: const CoinIcon(size: 20),
                  label: const Text('REVIVE (100 COINS)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.blueButtonTop,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextButton(
              onPressed: () {
                SoundService.instance.playButtonTap();
                Navigator.of(context).pop();
                store.restartLevel();
              },
              child: const Text(
                'RETRY LEVEL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFEF4444),
                  fontSize: 15,
                ),
              ),
            ),
            const DeveloperCreditBadge(
              key: Key('failed_developer_credit'),
              variant: DeveloperCreditVariant.subtle,
              padding: EdgeInsets.only(top: 6),
            ),
          ],
        ),
      ),
    );
  }
}
