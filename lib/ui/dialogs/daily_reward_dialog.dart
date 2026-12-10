import 'package:flutter/material.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/glossy_button.dart';

/// 7-day streak reward dialog (day 7 also gives a free Hammer).
class DailyRewardDialog extends StatelessWidget {
  final GameStore store;
  const DailyRewardDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      builder: (_) => DailyRewardDialog(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        final canClaim = store.canClaimDaily();
        final current = store.nextDailyDay();
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 28),
                    Expanded(
                      child: Center(
                        child: OutlinedGameText(
                          'DAILY REWARD',
                          fontSize: 24,
                          fillColor: AppTheme.boosterYellowTop,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close_rounded, size: 28, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  canClaim ? 'Come back every day for bigger rewards!' : 'Reward collected. See you tomorrow!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final claimed = day < current || (day == current && !canClaim);
                    final isToday = day == current && canClaim;
                    return _dayTile(day, claimed, isToday);
                  }),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GlossyButton(
                    key: const Key('claim_daily_button'),
                    label: canClaim
                        ? 'CLAIM +${GameStore.dailyRewards[current - 1]}'
                        : 'COME BACK TOMORROW',
                    fontSize: 17,
                    enabled: canClaim,
                    onTap: canClaim ? () => store.claimDaily() : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dayTile(int day, bool claimed, bool isToday) {
    final amount = GameStore.dailyRewards[day - 1];
    return Container(
      width: day == 7 ? 150 : 70,
      height: 82,
      decoration: BoxDecoration(
        color: claimed
            ? const Color(0xFFE3F6DC)
            : (isToday ? AppTheme.boosterYellowTop : AppTheme.boardCreamBg),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isToday ? AppTheme.boosterYellowBorder : const Color(0xFFD1D5DB),
          width: isToday ? 3 : 1.8,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'DAY $day',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          if (claimed)
            const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9E2E), size: 28)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CoinIcon(size: 22),
                if (day == 7) ...[
                  const SizedBox(width: 6),
                  const HammerBoosterIcon(size: 26),
                ],
              ],
            ),
          const SizedBox(height: 2),
          Text(
            '$amount',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.outlineDark),
          ),
        ],
      ),
    );
  }
}
