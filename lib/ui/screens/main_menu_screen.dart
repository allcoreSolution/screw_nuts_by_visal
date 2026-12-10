import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../dialogs/daily_reward_dialog.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/glossy_button.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'themes_screen.dart';

/// Home screen: Play, Levels, Shop, Themes, Daily reward and Settings.
class MainMenuScreen extends StatefulWidget {
  final GameStore store;
  const MainMenuScreen({super.key, required this.store});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  GameStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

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
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.boardCreamBg, AppTheme.boardCreamDark],
              ),
            ),
            child: SafeArea(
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
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1.05).animate(
                      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                    ),
                    child: const OnScrewNutsLogo(size: 150),
                  ),
                  const SizedBox(height: 12),
                  OutlinedGameText('ONSCREWNUTS', fontSize: 34, strokeWidth: 5),
                  const SizedBox(height: 6),
                  Text(
                    '${store.levelsWon} levels cleared',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                  const Spacer(flex: 2),
                  SizedBox(
                    width: 250,
                    child: GlossyButton(
                      key: const Key('play_button'),
                      label: 'PLAY  •  LEVEL ${store.currentLevel}',
                      icon: Icons.play_arrow_rounded,
                      height: 68,
                      fontSize: 22,
                      onTap: _play,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
