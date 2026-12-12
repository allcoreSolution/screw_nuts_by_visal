import 'package:flutter/material.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_pack.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import '../widgets/glossy_button.dart';

/// Theme gallery: preview, apply, unlock by level or buy with coins.
class ThemesScreen extends StatelessWidget {
  final GameStore store;
  const ThemesScreen({super.key, required this.store});

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));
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
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: OutlinedGameText('THEMES', fontSize: 26, strokeWidth: 4.5),
                          ),
                        ),
                        CoinChip(coins: store.coins),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: ThemeRegistry.all.length,
                      itemBuilder: (context, i) => _card(context, ThemeRegistry.all[i]),
                    ),
                  ),
                  const DeveloperCreditBadge(
                    key: Key('themes_developer_credit'),
                    variant: DeveloperCreditVariant.pill,
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, ThemePack t) {
    final unlocked = store.isThemeUnlocked(t);
    final selected = store.selectedThemeId == t.id;

    return Container(
      key: Key('theme_card_${t.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? AppTheme.boosterYellowBorder : AppTheme.outlineDark,
          width: selected ? 4 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _preview(t, unlocked),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.outlineDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t.tagline,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 122, child: _action(context, t, unlocked, selected)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(ThemePack t, bool unlocked) {
    const screws = [ScrewColor.blue, ScrewColor.green, ScrewColor.orange, ScrewColor.pink];
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
      child: Container(
        height: 92,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.bg, t.bgDark],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final c in screws)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ScrewHeadWidget(color: c, size: 30),
                    ),
                  const SizedBox(width: 12),
                  Container(
                    width: 54,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [t.greenTop, t.greenBottom],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.outlineDark, width: 2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [t.yellowTop, t.yellowBottom],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.outlineDark, width: 2),
                    ),
                  ),
                ],
              ),
            ),
            if (!unlocked)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.28),
                  child: const Icon(Icons.lock_rounded, color: Colors.white, size: 34),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _action(BuildContext context, ThemePack t, bool unlocked, bool selected) {
    if (selected) {
      return const GlossyButton(
        label: 'SELECTED',
        height: 42,
        fontSize: 13,
        enabled: false,
      );
    }
    if (unlocked) {
      return GlossyButton(
        key: Key('apply_${t.id}'),
        label: 'APPLY',
        height: 42,
        fontSize: 15,
        onTap: () => store.selectTheme(t.id),
      );
    }
    if (t.unlockLevel > 0) {
      return GlossyButton(
        label: 'LEVEL ${t.unlockLevel}',
        icon: Icons.lock_rounded,
        height: 42,
        fontSize: 13,
        top: const Color(0xFFC9CDD3),
        bottom: const Color(0xFF9EA3AB),
        onTap: () => _snack(
          context,
          'Reach level ${t.unlockLevel} to unlock ${t.name} (you are at ${store.highestLevel}).',
        ),
      );
    }
    return GlossyButton(
      key: Key('buy_${t.id}'),
      label: '${t.unlockCoins}',
      icon: Icons.monetization_on_rounded,
      height: 42,
      fontSize: 15,
      top: AppTheme.boosterYellowTop,
      bottom: AppTheme.boosterYellowBottom,
      onTap: () {
        if (!store.buyTheme(t)) {
          _snack(
            context,
            'Not enough coins. You need ${t.unlockCoins - store.coins} more.',
          );
        }
      },
    );
  }
}
