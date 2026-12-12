import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../dialogs/daily_reward_dialog.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import '../widgets/floating_3d_backdrop.dart';
import '../widgets/glossy_button.dart';
import '../widgets/tier_gem_icon.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'themes_screen.dart';

/// 3D Home Screen: Floating 3D workshop backdrop, levitating 3D hero logo stage,
/// 3D tier/stars progress pill, and chunky 3D extruded arcade buttons.
class MainMenuScreen extends StatefulWidget {
  final GameStore store;
  const MainMenuScreen({super.key, required this.store});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _floatCtrl;

  GameStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    )..repeat();

    // Offer today's daily reward once when the menu first opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && store.canClaimDaily()) {
        DailyRewardDialog.show(context, store);
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  void _push(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _play() {
    if (store.status != LevelStatus.playing) store.restartLevel();
    _push(GameScreen(store: store));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        final currentTier = LevelTierInfo.forLevel(store.currentLevel);

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -0.35),
                radius: 1.15,
                colors: [
                  Color.lerp(AppTheme.boardCreamBg, Colors.white, 0.28)!,
                  AppTheme.boardCreamBg,
                  AppTheme.boardCreamDark,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Subtle animated 3D floating hex nuts, metallic bolts, golden stars & rays
                Positioned.fill(
                  child: Floating3DBackdrop(
                    key: const Key('home_3d_backdrop'),
                    animation: _floatCtrl,
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Row(
                          children: [
                            CoinChip(coins: store.coins),
                            const Spacer(),
                            RoundIconButton(
                              key: const Key('daily_button'),
                              icon: Icons.card_giftcard_rounded,
                              tooltip: 'Daily reward',
                              showBadge: store.canClaimDaily(),
                              onTap: () => DailyRewardDialog.show(context, store),
                            ),
                            const SizedBox(width: 10),
                            RoundIconButton(
                              key: const Key('settings_button'),
                              icon: Icons.settings_rounded,
                              tooltip: 'Settings',
                              onTap: () => _push(SettingsScreen(store: store)),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      // 3D Levitating Hero Logo Stage with perspective tilt & ground shadow
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, child) {
                          final v = Curves.easeInOut.transform(_pulse.value);
                          final dy = (v - 0.5) * -8.0;
                          final scale = 0.97 + v * 0.05;
                          final shadowScale = 1.0 - v * 0.10;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0014)
                                  ..rotateX(0.06 - v * 0.04)
                                  ..rotateY(math.sin(_floatCtrl.value * math.pi * 2) * 0.06)
                                  ..translateByDouble(0.0, dy, 0.0, 1.0)
                                  ..scaleByDouble(scale, scale, 1.0, 1.0),
                                child: child,
                              ),
                              const SizedBox(height: 8),
                              Transform.scale(
                                scaleX: shadowScale,
                                scaleY: 1.0,
                                child: Container(
                                  width: 118,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.24),
                                        Colors.black.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                        child: const OnScrewNutsLogo(size: 154),
                      ),
                      const SizedBox(height: 6),
                      // 3D Layered Title Text
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.translate(
                                offset: const Offset(0, 3.5),
                                child: OutlinedGameText(
                                  'ONSCREWNUTS',
                                  fontSize: 33,
                                  fillColor: const Color(0xFF2B231E),
                                  strokeColor: const Color(0xFF2B231E),
                                  strokeWidth: 5.5,
                                ),
                              ),
                              const OutlinedGameText(
                                'ONSCREWNUTS',
                                fontSize: 33,
                                strokeWidth: 5.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // 3D Raised Tier & Star Progress Pill Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            key: const Key('home_3d_progress_pill'),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFFFFF), Color(0xFFEBEFF5)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppTheme.outlineDark, width: 2.2),
                              boxShadow: [
                                const BoxShadow(
                                  color: Color(0xFF9AA4B2),
                                  offset: Offset(0, 3.5),
                                  blurRadius: 0,
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  offset: const Offset(0, 5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TierGemIcon(tier: currentTier, size: 22),
                                const SizedBox(width: 6),
                                Text(
                                  currentTier.displayTitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.outlineDark,
                                  ),
                                ),
                                Container(
                                  width: 1.5,
                                  height: 14,
                                  margin: const EdgeInsets.symmetric(horizontal: 9),
                                  color: const Color(0xFFCBD5E1),
                                ),
                                Text(
                                  '${store.levelsWon} cleared',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                                Container(
                                  width: 1.5,
                                  height: 14,
                                  margin: const EdgeInsets.symmetric(horizontal: 9),
                                  color: const Color(0xFFCBD5E1),
                                ),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 17,
                                  color: Color(0xFFF5B400),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${store.totalCampaignStars}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      SizedBox(
                        width: 262,
                        child: GlossyButton(
                          key: const Key('play_button'),
                          label: 'PLAY  •  LEVEL ${store.currentLevel}',
                          icon: Icons.play_arrow_rounded,
                          height: 66,
                          fontSize: 21,
                          onTap: _play,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Expanded(
                              child: GlossyButton(
                                key: const Key('levels_button'),
                                label: 'LEVELS',
                                icon: Icons.grid_view_rounded,
                                height: 52,
                                fontSize: 14,
                                top: AppTheme.blueButtonTop,
                                bottom: AppTheme.blueButtonBottom,
                                onTap: () => _push(LevelSelectScreen(store: store)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: GlossyButton(
                                key: const Key('shop_button'),
                                label: 'SHOP',
                                icon: Icons.storefront_rounded,
                                height: 52,
                                fontSize: 14,
                                top: AppTheme.boosterYellowTop,
                                bottom: AppTheme.boosterYellowBottom,
                                onTap: () => _push(ShopScreen(store: store)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: GlossyButton(
                                key: const Key('themes_button'),
                                label: 'THEMES',
                                icon: Icons.palette_rounded,
                                height: 52,
                                fontSize: 14,
                                top: AppTheme.blueButtonTop,
                                bottom: AppTheme.blueButtonBottom,
                                onTap: () => _push(ThemesScreen(store: store)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      const DeveloperCreditBadge(
                        key: Key('home_developer_credit'),
                        variant: DeveloperCreditVariant.pill,
                        padding: EdgeInsets.only(bottom: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
