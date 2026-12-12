import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../levels/level_generator.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../dialogs/daily_reward_dialog.dart';
import '../dialogs/unlock_level_dialog.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import '../widgets/glossy_button.dart';
import '../widgets/tier_gem_icon.dart';
import '../widgets/workshop_levels_backdrop.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

/// Vertical 6-Tier Levels browser (Beginner 1–50 through Legend 421–500)
/// with 3D faceted hexagon gem cards, per-tier level grid sub-view,
/// top-right quick Unlock/Jump sheet, and star progress counters.
class LevelSelectScreen extends StatefulWidget {
  final GameStore store;

  /// Optional initial tier to open directly into its level grid.
  final LevelTier? initialTier;

  const LevelSelectScreen({
    super.key,
    required this.store,
    this.initialTier,
  });

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  LevelTier? _selectedTier;

  GameStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _selectedTier = widget.initialTier;
  }

  int _clearedInTier(LevelTier tier) {
    int count = 0;
    for (int l = tier.startLevel; l <= tier.endLevel; l++) {
      if ((store.levelStars[l] ?? 0) > 0) count++;
    }
    return count;
  }

  Future<void> _showQuickUnlockAndJumpSheet(BuildContext scaffoldCtx) async {
    final messenger = ScaffoldMessenger.of(scaffoldCtx);
    await showModalBottomSheet<void>(
      context: scaffoldCtx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6DCE5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.lock_open_rounded, color: Color(0xFFE5A400), size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Unlock Tiers & Jump (1–500)',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  CoinChip(coins: store.coins),
                ],
              ),
              const SizedBox(height: 14),
              // Quick Jump to Level (1-500)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('jump_to_level_btn'),
                  onPressed: () async {
                    SoundService.instance.playButtonTap();
                    Navigator.of(sheetCtx).pop();
                    await _showJumpToLevelDialog(scaffoldCtx);
                  },
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text(
                    'GO TO LEVEL NUMBER (1–500)',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: LevelTier.values.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final tier = LevelTier.values[i];
                    final unlocked = store.isTierFullyUnlocked(tier);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6FAF8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2EBE6)),
                      ),
                      child: Row(
                        children: [
                          TierGemIcon(tier: tier, size: 32),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tier.displayTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                Text(
                                  tier.rangeLabel,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (unlocked)
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 18),
                                SizedBox(width: 4),
                                Text(
                                  'OPEN',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF16A34A),
                                  ),
                                ),
                              ],
                            )
                          else
                            ElevatedButton(
                              key: Key('sheet_unlock_tier_${tier.name}'),
                              onPressed: () async {
                                SoundService.instance.playButtonTap();
                                Navigator.of(sheetCtx).pop();
                                final didUnlock = await UnlockTierDialog.show(
                                  scaffoldCtx,
                                  store: store,
                                  tier: tier,
                                );
                                if (didUnlock == true && mounted) {
                                  messenger
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text('${tier.displayTitle} tier unlocked!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFD84D),
                                foregroundColor: const Color(0xFF3E352F),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'UNLOCK',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showJumpToLevelDialog(BuildContext scaffoldCtx) async {
    final picked = await showDialog<int>(
      context: scaffoldCtx,
      builder: (_) => _JumpToLevelDialog(initialLevel: store.currentLevel),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTier = LevelTierInfo.forLevel(picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        final activeTier = _selectedTier;

        return ScaffoldMessenger(
          child: Scaffold(
            body: Builder(
              builder: (scaffoldCtx) => WorkshopLevelsBackdrop(
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildTopBar(scaffoldCtx, activeTier),
                      if (activeTier == null)
                        const Padding(
                          padding: EdgeInsets.only(top: 2, bottom: 6),
                          child: OnScrewNutsLevelsCrest(
                            key: Key('levels_wooden_crest'),
                            boardLabel: 'Levels',
                          ),
                        ),
                      Expanded(
                        child: activeTier == null
                            ? _buildVerticalTierList()
                            : _buildTierLevelsGrid(scaffoldCtx, activeTier),
                      ),
                      const DeveloperCreditBadge(
                        key: Key('levels_developer_credit'),
                        variant: DeveloperCreditVariant.onDark,
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext scaffoldCtx, LevelTier? activeTier) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          _metallicCircleButton(
            key: const Key('levels_back_btn'),
            icon: Icons.arrow_back_rounded,
            iconColor: Colors.white,
            onTap: () {
              SoundService.instance.playButtonTap();
              if (activeTier != null) {
                setState(() => _selectedTier = null);
              } else {
                Navigator.of(scaffoldCtx).pop();
              }
            },
          ),
          const SizedBox(width: 8),
          if (activeTier == null) ...[
            // Reference-style glossy dark Star/Coin balance pill with green '+' Shop button
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _buildWorkshopCoinPill(scaffoldCtx),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _metallicCircleButton(
              key: const Key('levels_unlock_action_btn'),
              icon: Icons.lock_open_rounded,
              iconColor: const Color(0xFFFFD84D),
              onTap: () {
                SoundService.instance.playButtonTap();
                _showQuickUnlockAndJumpSheet(scaffoldCtx);
              },
            ),
            const SizedBox(width: 7),
            _metallicCircleButton(
              key: const Key('levels_daily_gift_btn'),
              icon: Icons.card_giftcard_rounded,
              iconColor: const Color(0xFFFFD84D),
              onTap: () {
                SoundService.instance.playButtonTap();
                DailyRewardDialog.show(scaffoldCtx, store);
              },
            ),
            const SizedBox(width: 7),
            _metallicCircleButton(
              key: const Key('levels_settings_btn'),
              icon: Icons.settings_rounded,
              iconColor: Colors.white,
              onTap: () {
                SoundService.instance.playButtonTap();
                Navigator.of(scaffoldCtx).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(store: store),
                  ),
                );
              },
            ),
          ] else ...[
            Expanded(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFCC96E), Color(0xFFE58F32), Color(0xFFC26718)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF6B3409), width: 2.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF5A2906),
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    activeTier.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF471C04),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildWorkshopCoinPill(scaffoldCtx),
          ],
        ],
      ),
    );
  }

  Widget _buildWorkshopCoinPill(BuildContext scaffoldCtx) {
    return GestureDetector(
      key: const Key('levels_coin_pill'),
      onTap: () {
        SoundService.instance.playButtonTap();
        Navigator.of(scaffoldCtx).push(
          MaterialPageRoute<void>(
            builder: (_) => ShopScreen(store: store),
          ),
        );
      },
      child: Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF284C8C), Color(0xFF162D5A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF9AC5F8), width: 2.0),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF0A1733),
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              offset: const Offset(0, 4),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF494), Color(0xFFFFB703)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: const Color(0xFF8C4600), width: 1.6),
              ),
              child: const Icon(
                Icons.star_rounded,
                size: 18,
                color: Color(0xFF9A4D00),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              '${store.coins}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
                shadows: [
                  Shadow(color: Color(0x99000000), offset: Offset(0, 1.5), blurRadius: 1),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF7AF03B), Color(0xFF209A12)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: const Color(0xFF104F08), width: 1.6),
              ),
              child: const Icon(Icons.add_rounded, size: 17, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metallicCircleButton({
    required Key key,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: 39,
        height: 39,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF567EB8), Color(0xFF28477A), Color(0xFF193057)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(color: const Color(0xFFC5DCF7), width: 2.2),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF0D1D3B),
              offset: Offset(0, 3.2),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              offset: const Offset(0, 5),
              blurRadius: 7,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              left: 8,
              right: 8,
              height: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.26),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            Icon(icon, color: iconColor, size: 21),
          ],
        ),
      ),
    );
  }

  /// View 1: Vertical stack of 6 glossy 3D metallic pill tier cards
  /// (Beginner Green -> Intermediate Blue -> Advanced Purple -> Expert Amber -> Master Gold -> Legend Crimson).
  Widget _buildVerticalTierList() {
    return ListView.separated(
      key: const Key('vertical_tiers_list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      itemCount: LevelTier.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 11),
      itemBuilder: (context, index) {
        final tier = LevelTier.values[index];
        final cleared = _clearedInTier(tier);
        final total = tier.totalLevels;
        return _WorkshopTierPillCard(
          key: Key('tier_card_${tier.name}'),
          tier: tier,
          cleared: cleared,
          total: total,
          onTap: () {
            SoundService.instance.playButtonTap();
            setState(() => _selectedTier = tier);
          },
        );
      },
    );
  }

  /// View 2: Dedicated 4-column lazy level grid for the tapped vertical tier.
  Widget _buildTierLevelsGrid(BuildContext scaffoldCtx, LevelTier tier) {
    final cleared = _clearedInTier(tier);
    final total = tier.totalLevels;
    final tierFullyUnlocked = store.isTierFullyUnlocked(tier);

    return CustomScrollView(
      key: Key('tier_grid_scroll_${tier.name}'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            key: Key('tier_header_${tier.name}'),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tier.topColor, tier.bottomColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.outlineDark, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  TierBoltMedallion(tier: tier, size: 46),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedGameText(
                                '${tier.label} TIER',
                                fontSize: 14.5,
                                strokeWidth: 2.8,
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'LV ${tier.startLevel}-${tier.endLevel}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tier.tagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.94),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (!tierFullyUnlocked)
                    GestureDetector(
                      key: Key('unlock_tier_btn_${tier.name}'),
                      onTap: () async {
                        SoundService.instance.playButtonTap();
                        final messenger = ScaffoldMessenger.of(scaffoldCtx);
                        final didUnlock = await UnlockTierDialog.show(
                          scaffoldCtx,
                          store: store,
                          tier: tier,
                        );
                        if (didUnlock == true && mounted) {
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('${tier.displayTitle} tier unlocked!'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFE566), Color(0xFFF5B81E)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: AppTheme.outlineDark, width: 1.8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_open_rounded, size: 13, color: AppTheme.outlineDark),
                            SizedBox(width: 3),
                            Text(
                              'UNLOCK',
                              style: TextStyle(
                                color: AppTheme.outlineDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: AppTheme.coinGold, size: 15),
                            const SizedBox(width: 2),
                            Text(
                              '$cleared/$total',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (tileCtx, index) {
                final lvl = tier.startLevel + index;
                return _tile(tileCtx, lvl, tier);
              },
              childCount: total,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.80,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, int level, LevelTier tier) {
    final unlocked = store.isLevelUnlocked(level);
    final current = level == store.currentLevel;
    final stars = store.levelStars[level] ?? 0;
    final isBoss = LevelTierInfo.isBossLevel(level);

    final Color top = !unlocked
        ? const Color(0xFFD5DAE1)
        : (current ? AppTheme.boosterYellowTop : tier.topColor);
    final Color bottom = !unlocked
        ? const Color(0xFFAAB2BD)
        : (current ? AppTheme.boosterYellowBottom : tier.bottomColor);

    return GestureDetector(
      key: Key('level_tile_$level'),
      onTap: () async {
        SoundService.instance.playButtonTap();
        if (!unlocked) {
          final messenger = ScaffoldMessenger.of(context);
          final nav = Navigator.of(context);
          final didUnlock = await UnlockLevelDialog.show(
            context,
            store: store,
            level: level,
          );
          if (didUnlock == true && mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Level $level unlocked!'),
                  action: SnackBarAction(
                    label: 'PLAY',
                    onPressed: () {
                      SoundService.instance.playButtonTap();
                      store.loadLevel(level);
                      nav.push(
                        MaterialPageRoute<void>(builder: (_) => GameScreen(store: store)),
                      );
                    },
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
          }
          return;
        }
        store.loadLevel(level);
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => GameScreen(store: store)),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, bottom],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isBoss && unlocked ? AppTheme.coinGold : AppTheme.outlineDark,
                width: isBoss ? 2.8 : 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (unlocked)
                  OutlinedGameText('$level', fontSize: 19, strokeWidth: 3.0)
                else ...[
                  const Icon(Icons.lock_rounded, color: Colors.white, size: 17),
                  const SizedBox(height: 1),
                  Text(
                    '$level',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 3),
                if (unlocked)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (s) => Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: s < stars
                            ? AppTheme.coinGold
                            : Colors.black.withValues(alpha: 0.22),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'UNLOCK',
                      style: TextStyle(
                        color: Color(0xFFFFE566),
                        fontSize: 7.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isBoss)
            Positioned(
              top: -6,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: unlocked ? AppTheme.coinGold : const Color(0xFF6B7280),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppTheme.outlineDark, width: 1.4),
                ),
                child: Text(
                  'BOSS',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: unlocked ? AppTheme.outlineDark : Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ensures LevelGenerator is referenced for level metadata inspection if needed.
LevelDefinition previewLevelMeta(int level) => LevelGenerator.generate(level);

class _JumpToLevelDialog extends StatefulWidget {
  final int initialLevel;
  const _JumpToLevelDialog({required this.initialLevel});

  @override
  State<_JumpToLevelDialog> createState() => _JumpToLevelDialogState();
}

class _JumpToLevelDialogState extends State<_JumpToLevelDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialLevel}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_controller.text.trim());
    if (n != null && n >= 1 && n <= LevelTierInfo.maxCampaignLevel) {
      Navigator.of(context).pop(n);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'GO TO LEVEL (1–500)',
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
      ),
      content: TextField(
        key: const Key('jump_level_input'),
        controller: _controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Enter 1 to ${LevelTierInfo.maxCampaignLevel}',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: const Icon(Icons.tag_rounded),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () {
            SoundService.instance.playButtonTap();
            Navigator.of(context).pop();
          },
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          key: const Key('jump_level_confirm'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.blueButtonTop,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            SoundService.instance.playButtonTap();
            _submit();
          },
          child: const Text('GO', style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}

/// Chunky 3D glossy metallic pill tier card matching the Workshop Levels reference:
/// Left 3D TierBoltMedallion | Center 3D-outlined Title + Range + Star Progress | Right 3D Play Circle.
class _WorkshopTierPillCard extends StatefulWidget {
  final LevelTier tier;
  final int cleared;
  final int total;
  final VoidCallback onTap;

  const _WorkshopTierPillCard({
    super.key,
    required this.tier,
    required this.cleared,
    required this.total,
    required this.onTap,
  });

  @override
  State<_WorkshopTierPillCard> createState() => _WorkshopTierPillCardState();
}

class _WorkshopTierPillCardState extends State<_WorkshopTierPillCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = TierWorkshopPalette.of(widget.tier);
    final depth = _pressed ? 1.5 : 4.5;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _pressed ? 2.5 : 0.0, 0),
        height: 78,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Main 3D Metallic Pill Capsule Body
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [p.pillLight, p.pillMid, p.pillDark],
                    stops: const [0.0, 0.48, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(39),
                  border: Border.all(color: p.rimColor, width: 2.6),
                  boxShadow: [
                    BoxShadow(
                      color: p.deepShadow,
                      offset: Offset(0, depth),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.30),
                      offset: Offset(0, depth + 3.5),
                      blurRadius: 9,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: Stack(
                    children: [
                      // Soft bright cream-white inner glow across center-right face (like reference!)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.05),
                                Colors.white.withValues(alpha: 0.36),
                                Colors.white.withValues(alpha: 0.14),
                              ],
                              stops: const [0.0, 0.56, 1.0],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                      // Top glossy horizontal specular bar
                      Positioned(
                        top: 3,
                        left: 24,
                        right: 24,
                        height: 15,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.56),
                                Colors.white.withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      // Subtle metallic workshop gear & tool watermark + corner rivets
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _TierPillWatermarkPainter(
                            tier: widget.tier,
                            tint: p.rimColor,
                          ),
                        ),
                      ),
                      // Bottom darker sheen band holding range & star count
                      Positioned(
                        left: 56,
                        right: 60,
                        bottom: 5,
                        height: 25,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.rimColor.withValues(alpha: 0.34),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Content Row: Left Medallion | Center Title + Range & Stars | Right 3D Play Circle
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 10, 2),
              child: Row(
                children: [
                  TierBoltMedallion(tier: widget.tier, size: 68),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Crisp 3D-outlined single Text widget (preserves findsOneWidget!)
                        Text(
                          widget.tier.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.08,
                            letterSpacing: 0.2,
                            shadows: [
                              Shadow(color: p.deepShadow, offset: const Offset(-1.5, -1.5)),
                              Shadow(color: p.deepShadow, offset: const Offset(1.5, -1.5)),
                              Shadow(color: p.deepShadow, offset: const Offset(-1.5, 1.5)),
                              Shadow(color: p.deepShadow, offset: const Offset(1.5, 1.5)),
                              Shadow(color: p.deepShadow, offset: const Offset(0, -1.6)),
                              Shadow(color: p.deepShadow, offset: const Offset(0, 1.8)),
                              Shadow(color: p.deepShadow, offset: const Offset(-1.6, 0)),
                              Shadow(color: p.deepShadow, offset: const Offset(1.6, 0)),
                              Shadow(color: p.deepShadow, offset: const Offset(0, 3.0)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.tier.rangeLabel,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Color(0xBB000000),
                                        offset: Offset(0, 1.2),
                                        blurRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 18,
                                  color: Color(0xFFFFDE3B),
                                  shadows: [
                                    Shadow(
                                      color: Color(0xCC6B3100),
                                      offset: Offset(0, 1.4),
                                      blurRadius: 1,
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${widget.cleared} / ${widget.total}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Color(0xBB000000),
                                        offset: Offset(0, 1.2),
                                        blurRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Right 3D Glossy Circular Play Button
                  _buildPlayCircle(p),
                ],
              ),
            ),

            // Beginner: playful green energy lines top-left of capsule
            if (widget.tier == LevelTier.easy)
              Positioned(
                left: -8,
                top: -6,
                child: CustomPaint(
                  size: const Size(24, 24),
                  painter: _BeginnerRaysPainter(),
                ),
              ),

            // Advanced: playful twin golden stars on top-right edge of play circle
            if (widget.tier == LevelTier.hard)
              const Positioned(
                right: -3,
                top: -4,
                child: Icon(
                  Icons.star_rounded,
                  size: 22,
                  color: Color(0xFFFFDE3B),
                  shadows: [
                    Shadow(color: Color(0xCC6B3100), offset: Offset(0, 1.5)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayCircle(TierWorkshopPalette p) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [p.playTop, p.playBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.92), width: 2.4),
        boxShadow: [
          BoxShadow(
            color: p.rimColor,
            offset: const Offset(0, 3.2),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 4.5),
            blurRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 4,
            left: 11,
            right: 11,
            height: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.36),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 32,
              color: Colors.white,
              shadows: [
                Shadow(color: p.deepShadow, offset: const Offset(0, 1.8), blurRadius: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TierPillWatermarkPainter extends CustomPainter {
  final LevelTier tier;
  final Color tint;

  const _TierPillWatermarkPainter({
    required this.tier,
    required this.tint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle corner rivets on metallic bezel
    final rivet = Paint()..color = Colors.white.withValues(alpha: 0.45);
    final rivetRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = tint.withValues(alpha: 0.45);
    for (final pt in [
      Offset(size.width - 66, 9),
      Offset(size.width - 66, size.height - 9),
    ]) {
      canvas.drawCircle(pt, 2.3, rivet);
      canvas.drawCircle(pt, 2.3, rivetRing);
    }

    // Subtle gear silhouette watermark in the right-center band
    final gearCenter = Offset(size.width * 0.72, size.height * 0.50);
    final gearPaint = Paint()..color = tint.withValues(alpha: 0.13);
    canvas.save();
    canvas.translate(gearCenter.dx, gearCenter.dy);
    const teeth = 8;
    for (int i = 0; i < teeth; i++) {
      canvas.save();
      canvas.rotate(i * (math.pi * 2 / teeth));
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-3.5, -22, 7, 8), const Radius.circular(2)),
        gearPaint,
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, 16, gearPaint);
    canvas.drawCircle(Offset.zero, 7.5, Paint()..color = Colors.white.withValues(alpha: 0.18));
    canvas.restore();

    // Extra warm golden sparkle accents inside Master & Legend pills
    if (tier == LevelTier.master || tier == LevelTier.legend) {
      final sparkColor = const Color(0xFFFFF494).withValues(alpha: 0.85);
      _drawSparkle(canvas, Offset(size.width * 0.67, size.height * 0.34), 6.0, sparkColor);
      _drawSparkle(canvas, Offset(size.width * 0.73, size.height * 0.60), 4.8, sparkColor);
    }
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TierPillWatermarkPainter old) =>
      old.tier != tier || old.tint != tint;
}

class _BeginnerRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = const Color(0xFFA8F53B)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    final outline = Paint()
      ..color = const Color(0xFF145207)
      ..strokeWidth = 6.2
      ..strokeCap = StrokeCap.round;

    const rays = [
      (Offset(14, 15), Offset(2, 12)),
      (Offset(17, 11), Offset(7, 2)),
      (Offset(21, 9), Offset(18, 0)),
    ];
    for (final r in rays) {
      canvas.drawLine(r.$1, r.$2, outline);
      canvas.drawLine(r.$1, r.$2, fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
