import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/box_celebration_overlay.dart';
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
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: SingleChildScrollView(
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
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('RESTART'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.blueButtonTop,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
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
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('RESUME'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.greenButtonTop,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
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
        ),
      );
      },
    );
  }
}

/// 3D Royal Level Win Celebration Dialog matching the golden-framed celebration artwork:
/// Radiant 3-Star Arch + Confetti | Tier Curved Ribbon | Crimson-Gold LEVEL X CLEARED! Ribbon |
/// Golden +XX COINS Pill | 3D Blue 2X COINS AD & Green NEXT LEVEL >> Buttons | Corner-Star Footer.
class LevelWinDialog extends StatefulWidget {
  final GameStore store;

  const LevelWinDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.70),
      builder: (_) => LevelWinDialog(store: store),
    );
  }

  @override
  State<LevelWinDialog> createState() => _LevelWinDialogState();
}

class _LevelWinDialogState extends State<LevelWinDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introCtrl;

  GameStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    )..forward();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reward = store.levelDef.rewardCoins;
    final tier = store.levelDef.tier;
    final earnedStars = store.lastStars.clamp(1, 3);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Center(
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 364),
            child: Padding(
              padding: const EdgeInsets.only(top: 52, bottom: 10),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // 1. Radiant Top Sunburst & Floating Celebratory Confetti Ribbons
                  Positioned(
                    top: -66,
                    left: -24,
                    right: -24,
                    height: 180,
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _introCtrl,
                        builder: (_, _) => CustomPaint(
                          painter: _WinConfettiSunburstPainter(
                            progress: Curves.easeOutCubic.transform(_introCtrl.value),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Main Golden-Beveled 3D Card Body
                  Container(
                    key: const Key('level_win_card'),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFEE85), Color(0xFFF6B724), Color(0xFFD9800A)],
                        stops: [0.0, 0.55, 1.0],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFFB35D00), width: 2.2),
                      boxShadow: [
                        const BoxShadow(
                          color: Color(0xFF9C4E00),
                          offset: Offset(0, 5.5),
                          blurRadius: 0,
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.34),
                          offset: const Offset(0, 12),
                          blurRadius: 22,
                        ),
                      ],
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(5.5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFFFFF), Color(0xFFFFFDF6), Color(0xFFFFF6DE)],
                          stops: [0.0, 0.72, 1.0],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(22.5),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.90),
                          width: 1.4,
                        ),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Subtle golden corner swooshes at bottom-left & bottom-right
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(21),
                              child: CustomPaint(
                                painter: _WinBottomCornersPainter(),
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 46, 16, 14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Upper Curved Tier Ribbon (e.g., ★ BEGINNER • FIRST TWIST ★)
                                _CurvedTierRibbon(
                                  tier: tier,
                                  text: '${tier.label} • ${store.levelDef.name.toUpperCase()}',
                                ),
                                const SizedBox(height: 6),

                                // Wide Curved Crimson-Red & Gold LEVEL X CLEARED! Ribbon
                                _CurvedLevelClearedRibbon(
                                  levelNumber: store.currentLevel,
                                ),

                                // Optional Tier Complete Bonus Banner (for tier finale levels)
                                if (store.lastLevelClearedTier) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [tier.topColor, tier.bottomColor],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: AppTheme.coinGold, width: 2),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${tier.label} TIER COMPLETE!',
                                          style: const TextStyle(
                                            color: AppTheme.coinGold,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          tier == LevelTier.master || tier == LevelTier.legend
                                              ? '+${store.lastTierBonus} Bonus Coins & +1 Free Hammer!'
                                              : '+${store.lastTierBonus} Tier Bonus Coins!',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 14),

                                // Golden +XX COINS 3D Pill with Flanking Sparkles
                                _GoldenRewardCoinsPill(rewardCoins: reward),

                                const SizedBox(height: 16),

                                // Glossy 3D Royal-Blue 2X COINS (+XX) AD Pill Button
                                _WinArcadePillButton(
                                  key: const Key('win_double_coins_btn'),
                                  topColor: const Color(0xFF47BAFF),
                                  midColor: const Color(0xFF1576ED),
                                  bottomColor: const Color(0xFF0A47B5),
                                  rimColor: const Color(0xFF073182),
                                  onTap: () async {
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
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.ondemand_video_rounded,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 8),
                                        Text.rich(
                                          TextSpan(
                                            style: const TextStyle(
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.3,
                                              shadows: [
                                                Shadow(
                                                  color: Color(0xAA052054),
                                                  offset: Offset(0, 1.8),
                                                  blurRadius: 1,
                                                ),
                                              ],
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: '2X COINS ',
                                                style: TextStyle(color: Colors.white),
                                              ),
                                              TextSpan(
                                                text: '(+${reward * 2})',
                                                style: const TextStyle(color: Color(0xFFFFE548)),
                                              ),
                                              const TextSpan(
                                                text: ' AD',
                                                style: TextStyle(color: Colors.white),
                                              ),
                                            ],
                                          ),
                                          maxLines: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 11),

                                // Glossy 3D Emerald-Green NEXT LEVEL >> Pill Button
                                _WinArcadePillButton(
                                  key: const Key('win_next_level_btn'),
                                  topColor: const Color(0xFF7AF22A),
                                  midColor: const Color(0xFF28B510),
                                  bottomColor: const Color(0xFF157E06),
                                  rimColor: const Color(0xFF0E5C04),
                                  onTap: () {
                                    SoundService.instance.playButtonTap();
                                    Navigator.of(context).pop();
                                    store.nextLevel();
                                  },
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'NEXT LEVEL',
                                          style: TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                            shadows: [
                                              Shadow(color: Color(0xFF0B4A02), offset: Offset(-1.2, -1.2)),
                                              Shadow(color: Color(0xFF0B4A02), offset: Offset(1.2, -1.2)),
                                              Shadow(color: Color(0xFF0B4A02), offset: Offset(-1.2, 1.2)),
                                              Shadow(color: Color(0xFF0B4A02), offset: Offset(1.2, 1.2)),
                                              Shadow(color: Color(0xFF0B4A02), offset: Offset(0, 2.4)),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.fast_forward_rounded,
                                          color: Colors.white,
                                          size: 28,
                                          shadows: [
                                            Shadow(color: Color(0xAA0B4A02), offset: Offset(0, 1.8)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Branded Footer: — Developed by Vishal Chauhan —
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  child: Row(
                                    key: const Key('win_developer_credit'),
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 18,
                                        height: 1.3,
                                        color: const Color(0xFFD4B584),
                                      ),
                                      const SizedBox(width: 7),
                                      const Flexible(
                                        child: Text(
                                          kDeveloperCreditText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Color(0xFF472508),
                                            fontSize: 11.2,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Container(
                                        width: 18,
                                        height: 1.3,
                                        color: const Color(0xFFD4B584),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 3. Overlapping 3D Golden Star Arch perched atop the frame
                  Positioned(
                    top: -42,
                    child: SizedBox(
                      key: const Key('win_stars_arch'),
                      width: 244,
                      height: 86,
                      child: AnimatedBuilder(
                        animation: _introCtrl,
                        builder: (_, _) => CustomPaint(
                          painter: _WinStarsArchPainter(
                            earnedStars: earnedStars,
                            progress: _introCtrl.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WinStarsArchPainter extends CustomPainter {
  final int earnedStars;
  final double progress;

  const _WinStarsArchPainter({
    required this.earnedStars,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final configs = [
      (Offset(size.width * 0.22, size.height * 0.56), 27.0, -0.18, 0.0),
      (Offset(size.width * 0.50, size.height * 0.38), 37.0, 0.0, 0.16),
      (Offset(size.width * 0.78, size.height * 0.56), 27.0, 0.18, 0.32),
    ];

    for (int i = 0; i < 3; i++) {
      final (pos, baseR, rot, delay) = configs[i];
      final localT = ((progress - delay) / 0.55).clamp(0.0, 1.0);
      final pop = Curves.easeOutBack.transform(localT).clamp(0.0, 1.15);
      final r = baseR * pop;
      if (r <= 0.5) continue;

      if (i < earnedStars) {
        paintGlossyGoldenStar(canvas, pos, r, rotation: rot);
      } else {
        // Unearned star rendered as soft recessed metallic grey star
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(rot);
        final path = buildCartoonStarPath(Offset.zero, r, innerRatio: 0.52);
        canvas.drawPath(path, Paint()..color = const Color(0xFFD5DCE5));
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = const Color(0xFF94A3B8),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WinStarsArchPainter old) =>
      old.earnedStars != earnedStars || old.progress != progress;
}

class _WinConfettiSunburstPainter extends CustomPainter {
  final double progress;
  const _WinConfettiSunburstPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.48);
    final maxR = size.width * 0.52;

    // Warm golden radial starburst glow behind top stars
    canvas.drawCircle(
      center,
      maxR * 0.75,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.75 * progress),
            const Color(0xFFFFC11E).withValues(alpha: 0.28 * progress),
            const Color(0xFFFFC11E).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.75)),
    );

    const rays = 14;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFEE75).withValues(alpha: 0.45 * progress),
          const Color(0xFFFFEE75).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    for (int i = 0; i < rays; i++) {
      final a0 = -math.pi + (i / rays) * math.pi * 2;
      final a1 = a0 + (math.pi / rays) * 0.50;
      final p = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + math.cos(a0) * maxR, center.dy + math.sin(a0) * maxR)
        ..lineTo(center.dx + math.cos(a1) * maxR, center.dy + math.sin(a1) * maxR)
        ..close();
      canvas.drawPath(p, rayPaint);
    }

    // Colorful celebratory confetti ribbons around top and sides
    final confetti = [
      (Offset(size.width * 0.14, size.height * 0.22), -0.5, const Color(0xFF52E026)),
      (Offset(size.width * 0.24, size.height * 0.14), 0.6, const Color(0xFFFF4D8D)),
      (Offset(size.width * 0.08, size.height * 0.56), 0.4, const Color(0xFFFF4D8D)),
      (Offset(size.width * 0.20, size.height * 0.72), -0.4, const Color(0xFF2EA8FF)),
      (Offset(size.width * 0.80, size.height * 0.18), 0.5, const Color(0xFF2EA8FF)),
      (Offset(size.width * 0.88, size.height * 0.26), -0.3, const Color(0xFFFF7A1A)),
      (Offset(size.width * 0.90, size.height * 0.62), 0.5, const Color(0xFF52E026)),
      (Offset(size.width * 0.95, size.height * 0.82), -0.6, const Color(0xFFFF5CA8)),
    ];
    for (final c in confetti) {
      final pos = Offset.lerp(center, c.$1, 0.45 + 0.55 * progress)!;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(c.$2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -3, 12, 6), const Radius.circular(2)),
        Paint()..color = c.$3.withValues(alpha: progress),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WinConfettiSunburstPainter old) => old.progress != progress;
}

class _WinBottomCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cornerGrad = const LinearGradient(
      colors: [Color(0xFFFFEE82), Color(0xFFFFC11E)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    // Bottom-left golden swoosh corner
    final leftCorner = Path()
      ..moveTo(0, h - 46)
      ..quadraticBezierTo(16, h - 18, 56, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftCorner,
      Paint()..shader = cornerGrad.createShader(Rect.fromLTWH(0, h - 48, 60, 48)),
    );

    // Bottom-right golden swoosh corner
    final rightCorner = Path()
      ..moveTo(w, h - 46)
      ..quadraticBezierTo(w - 16, h - 18, w - 56, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightCorner,
      Paint()..shader = cornerGrad.createShader(Rect.fromLTWH(w - 60, h - 48, 60, 48)),
    );

    // Shiny 3D golden stars nestled in bottom-left and bottom-right corners
    paintGlossyGoldenStar(canvas, Offset(20, h - 19), 11.5, rotation: -0.2);
    paintGlossyGoldenStar(canvas, Offset(w - 20, h - 19), 11.5, rotation: 0.2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CurvedTierRibbon extends StatelessWidget {
  final LevelTier tier;
  final String text;

  const _CurvedTierRibbon({
    required this.tier,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TierRibbonPainter(
                topColor: tier.topColor,
                bottomColor: tier.bottomColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFE548)),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.2,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                      shadows: [
                        Shadow(color: Color(0xAA000000), offset: Offset(0, 1.2)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFE548)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TierRibbonPainter extends CustomPainter {
  final Color topColor;
  final Color bottomColor;

  const _TierRibbonPainter({
    required this.topColor,
    required this.bottomColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = Color.lerp(bottomColor, Colors.black, 0.35)!;

    // Left & right folded tails
    final tailPaint = Paint()..color = bottomColor;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = dark;

    final leftTail = Path()
      ..moveTo(32, 10)
      ..lineTo(6, 15)
      ..lineTo(15, 24)
      ..lineTo(8, 35)
      ..lineTo(36, 30)
      ..close();
    canvas.drawPath(leftTail, tailPaint);
    canvas.drawPath(leftTail, stroke);

    final rightTail = Path()
      ..moveTo(w - 32, 10)
      ..lineTo(w - 6, 15)
      ..lineTo(w - 15, 24)
      ..lineTo(w - 8, 35)
      ..lineTo(w - 36, 30)
      ..close();
    canvas.drawPath(rightTail, tailPaint);
    canvas.drawPath(rightTail, stroke);

    // Main arched banner body
    final body = Path()
      ..moveTo(22, 8)
      ..quadraticBezierTo(w / 2, 0, w - 22, 8)
      ..lineTo(w - 24, h - 6)
      ..quadraticBezierTo(w / 2, h - 13, 24, h - 6)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [topColor, bottomColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(body, stroke);
  }

  @override
  bool shouldRepaint(covariant _TierRibbonPainter old) =>
      old.topColor != topColor || old.bottomColor != bottomColor;
}

class _CurvedLevelClearedRibbon extends StatelessWidget {
  final int levelNumber;
  const _CurvedLevelClearedRibbon({required this.levelNumber});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -26,
            right: -26,
            top: 0,
            bottom: 0,
            child: CustomPaint(painter: _CrimsonClearedRibbonPainter()),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    shadows: [
                      Shadow(color: Color(0xFF520808), offset: Offset(-1.6, -1.6)),
                      Shadow(color: Color(0xFF520808), offset: Offset(1.6, -1.6)),
                      Shadow(color: Color(0xFF520808), offset: Offset(-1.6, 1.6)),
                      Shadow(color: Color(0xFF520808), offset: Offset(1.6, 1.6)),
                      Shadow(color: Color(0xFF420404), offset: Offset(0, 3.2)),
                    ],
                  ),
                  children: [
                    TextSpan(
                      text: 'LEVEL $levelNumber ',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const TextSpan(
                      text: 'CLEARED!',
                      style: TextStyle(color: Color(0xFFFFE53B)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrimsonClearedRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final darkRed = const Color(0xFF7D050D);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..color = darkRed;

    // Left & right folded crimson tails
    final tailGrad = const LinearGradient(
      colors: [Color(0xFFE01420), Color(0xFF9E0610)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final leftTail = Path()
      ..moveTo(26, 16)
      ..lineTo(2, 22)
      ..lineTo(14, 37)
      ..lineTo(6, 54)
      ..lineTo(36, 46)
      ..close();
    canvas.drawPath(leftTail, Paint()..shader = tailGrad.createShader(Rect.fromLTWH(0, 14, 40, 42)));
    canvas.drawPath(leftTail, stroke);

    final rightTail = Path()
      ..moveTo(w - 26, 16)
      ..lineTo(w - 2, 22)
      ..lineTo(w - 14, 37)
      ..lineTo(w - 6, 54)
      ..lineTo(w - 36, 46)
      ..close();
    canvas.drawPath(
      rightTail,
      Paint()..shader = tailGrad.createShader(Rect.fromLTWH(w - 40, 14, 40, 42)),
    );
    canvas.drawPath(rightTail, stroke);

    // Main arched crimson ribbon body
    final body = Path()
      ..moveTo(14, 12)
      ..quadraticBezierTo(w / 2, -2, w - 14, 12)
      ..lineTo(w - 18, h - 6)
      ..quadraticBezierTo(w / 2, h - 18, 18, h - 6)
      ..close();

    // Drop shadow
    canvas.drawPath(
      body.shift(const Offset(0, 3.5)),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    // Crimson gradient fill
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF4D45), Color(0xFFE61A24), Color(0xFFB50814)],
          stops: [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // Golden top & bottom trim border arcs
    final goldTrim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = const Color(0xFFFFDA47);
    final topArc = Path()
      ..moveTo(16, 14)
      ..quadraticBezierTo(w / 2, 1, w - 16, 14);
    final botArc = Path()
      ..moveTo(20, h - 8)
      ..quadraticBezierTo(w / 2, h - 20, w - 20, h - 8);
    canvas.drawPath(topArc, goldTrim);
    canvas.drawPath(botArc, goldTrim);

    canvas.drawPath(body, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoldenRewardCoinsPill extends StatelessWidget {
  final int rewardCoins;
  const _GoldenRewardCoinsPill({required this.rewardCoins});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFC11E), size: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF8C9), Color(0xFFFFE58A), Color(0xFFFFCF4D)],
                stops: [0.0, 0.55, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE09714), width: 2.0),
              boxShadow: [
                const BoxShadow(
                  color: Color(0xFFD6850A),
                  offset: Offset(0, 3.2),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: const Color(0xFFFFC11E).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(size: 34),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    '+$rewardCoins COINS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF472003),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFC11E), size: 18),
      ],
    );
  }
}

class _WinArcadePillButton extends StatefulWidget {
  final Color topColor;
  final Color midColor;
  final Color bottomColor;
  final Color rimColor;
  final VoidCallback onTap;
  final Widget child;

  const _WinArcadePillButton({
    super.key,
    required this.topColor,
    required this.midColor,
    required this.bottomColor,
    required this.rimColor,
    required this.onTap,
    required this.child,
  });

  @override
  State<_WinArcadePillButton> createState() => _WinArcadePillButtonState();
}

class _WinArcadePillButtonState extends State<_WinArcadePillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final depth = _pressed ? 1.5 : 4.2;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _pressed ? 2.5 : 0.0, 0),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.topColor, widget.midColor, widget.bottomColor],
            stops: const [0.0, 0.52, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: widget.rimColor, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: widget.rimColor,
              offset: Offset(0, depth),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              offset: Offset(0, depth + 3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              left: 20,
              right: 20,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.50),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: widget.child,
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 68),
              const SizedBox(height: 8),
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'NO HOLES LEFT!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.outlineDark,
                  ),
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
      ),
    );
  }
}
