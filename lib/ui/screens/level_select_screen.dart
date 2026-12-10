import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../levels/level_generator.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../dialogs/unlock_level_dialog.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/glossy_button.dart';
import 'game_screen.dart';

/// Tier-grouped level browser (Easy, Medium, Hard, Master, Legend) with star counts,
/// boss badges, and quick tier filter pills.
class LevelSelectScreen extends StatefulWidget {
  final GameStore store;
  const LevelSelectScreen({super.key, required this.store});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  LevelTier? _selectedTier; // null = show all tiers grouped

  GameStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        final legendEnd = math.max(95, store.highestLevel + 8);
        final tiersToShow =
            _selectedTier == null ? LevelTier.values : <LevelTier>[_selectedTier!];

        return ScaffoldMessenger(
          child: Scaffold(
            body: Builder(
              builder: (scaffoldCtx) => Container(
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
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: Row(
                          children: [
                            RoundIconButton(
                              icon: Icons.arrow_back_rounded,
                              onTap: () => Navigator.of(scaffoldCtx).pop(),
                            ),
                            Expanded(
                              child: Center(
                                child: OutlinedGameText(
                                  'SELECT LEVEL',
                                  fontSize: 22,
                                  strokeWidth: 4.0,
                                ),
                              ),
                            ),
                            CoinChip(coins: store.coins),
                          ],
                        ),
                      ),
                      _buildTierFilterBar(),
                      const SizedBox(height: 6),
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            for (final tier in tiersToShow) ...[
                              SliverToBoxAdapter(
                                child: _buildTierHeader(
                                  scaffoldCtx,
                                  tier,
                                  endLevel: tier == LevelTier.legend ? legendEnd : tier.endLevel,
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                                sliver: SliverGrid(
                                  delegate: SliverChildBuilderDelegate(
                                    (tileCtx, index) {
                                      final lvl = tier.startLevel + index;
                                      return _tile(tileCtx, lvl, tier);
                                    },
                                    childCount: (tier == LevelTier.legend
                                            ? legendEnd
                                            : tier.endLevel) -
                                        tier.startLevel +
                                        1,
                                  ),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.80,
                                  ),
                                ),
                              ),
                            ],
                            const SliverToBoxAdapter(child: SizedBox(height: 16)),
                          ],
                        ),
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

  Widget _buildTierFilterBar() {
    return SizedBox(
      height: 38,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _filterChip(
              key: const Key('tier_tab_all'),
              label: 'ALL',
              selected: _selectedTier == null,
              color: AppTheme.blueButtonTop,
              onTap: () => setState(() => _selectedTier = null),
            ),
            for (final tier in LevelTier.values) ...[
              const SizedBox(width: 6),
              _filterChip(
                key: Key('tier_tab_${tier.name}'),
                label: tier.label,
                icon: tier.icon,
                selected: _selectedTier == tier,
                color: tier.topColor,
                onTap: () => setState(() => _selectedTier = tier),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required Key key,
    required String label,
    IconData? icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: () {
        SoundService.instance.playButtonTap();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: AppTheme.outlineDark,
            width: selected ? 2.2 : 1.6,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
                color: selected ? Colors.white : AppTheme.outlineDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTierHeader(
    BuildContext scaffoldCtx,
    LevelTier tier, {
    required int endLevel,
  }) {
    final totalCount = endLevel - tier.startLevel + 1;
    int clearedCount = 0;
    int starsEarned = 0;
    for (int l = tier.startLevel; l <= endLevel; l++) {
      final st = store.levelStars[l] ?? 0;
      if (st > 0) clearedCount++;
      starsEarned += st;
    }

    final tierFullyUnlocked = store.isTierFullyUnlocked(tier);

    return Padding(
      key: Key('tier_header_${tier.name}'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [tier.topColor, tier.bottomColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outlineDark, width: 2.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.20),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.8),
              ),
              child: Icon(tier.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: OutlinedGameText(
                          '${tier.label} TIER',
                          fontSize: 14.5,
                          strokeWidth: 2.8,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tier == LevelTier.legend
                              ? 'LV ${tier.startLevel}+'
                              : 'LV ${tier.startLevel}-${tier.endLevel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tier.tagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (!tierFullyUnlocked) ...[
              GestureDetector(
                key: Key('unlock_tier_btn_${tier.name}'),
                onTap: () async {
                  SoundService.instance.playButtonTap();
                  final messenger = ScaffoldMessenger.of(scaffoldCtx);
                  final ok = await UnlockTierDialog.show(
                    scaffoldCtx,
                    store: store,
                    tier: tier,
                  );
                  if (ok == true && mounted) {
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('${tier.label} tier unlocked!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.boosterYellowTop, AppTheme.boosterYellowBottom],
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
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.outlineDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$clearedCount/$totalCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.coinGold, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        '$starsEarned',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, int level, LevelTier tier) {
    final unlocked = store.isLevelUnlocked(level);
    final current = level == store.currentLevel;
    final stars = store.levelStars[level] ?? 0;
    final isBoss = LevelTierInfo.isBossLevel(level);

    final Color top = !unlocked
        ? const Color(0xFFC9CDD3)
        : (current ? AppTheme.boosterYellowTop : tier.topColor);
    final Color bottom = !unlocked
        ? const Color(0xFF9EA3AB)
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
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [top, bottom],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isBoss && unlocked ? AppTheme.coinGold : AppTheme.outlineDark,
                  width: isBoss && unlocked ? 3.0 : 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (unlocked)
                    OutlinedGameText('$level', fontSize: 22, strokeWidth: 3.5)
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                        Text(
                          '$level',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  if (unlocked)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (i) => Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: i < stars ? AppTheme.coinGold : Colors.black26,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isBoss)
            Positioned(
              top: -6,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: unlocked ? AppTheme.coinGold : const Color(0xFF6B7280),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.outlineDark, width: 1.6),
                ),
                child: Text(
                  'BOSS',
                  style: TextStyle(
                    fontSize: 8,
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
