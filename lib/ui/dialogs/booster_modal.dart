import 'package:flutter/material.dart';
import '../../data/shop_catalog.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../screens/shop_screen.dart';
import '../widgets/cartoon_icons.dart';
import 'game_dialogs.dart';

/// Booster Unlock / Purchase Popup matching Reference Screenshot 5 (`DRILL` modal + Beginner Bundle).
class BoosterPurchaseModal extends StatelessWidget {
  final GameStore store;
  final BoosterType boosterType;

  const BoosterPurchaseModal({
    super.key,
    required this.store,
    required this.boosterType,
  });

  static Future<bool?> show(
    BuildContext context, {
    required GameStore store,
    required BoosterType boosterType,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => BoosterPurchaseModal(
        store: store,
        boosterType: boosterType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Stack(
              children: [
                // Top-left Coins Pill (matches Screenshot 5)
                Positioned(
                  top: 12,
                  left: 14,
                  child: GestureDetector(
                    onTap: () {
                      SoundService.instance.playButtonTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ShopScreen(store: store)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2623),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white, width: 2.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const CoinIcon(size: 24),
                              Positioned(
                                bottom: -2,
                                right: -3,
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF4CD92A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    size: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${store.coins}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Center Modal + Beginner Bundle Promo
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMainCard(context),
                          const SizedBox(height: 14),
                          _buildBeginnerPromoCard(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row with Title & Close X
          Row(
            children: [
              const SizedBox(width: 28),
              Expanded(
                child: Text(
                  boosterType.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.outlineDark,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  SoundService.instance.playButtonTap();
                  Navigator.of(context).pop(false);
                },
                child: const Icon(
                  Icons.close_rounded,
                  size: 28,
                  color: Color(0xFF9EA4AE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Preview Illustration Box
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
            ),
            child: _buildIllustrationPreview(),
          ),
          const SizedBox(height: 14),

          // Subtitle ("Add a hole")
          Text(
            boosterType.subtitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.outlineDark,
            ),
          ),
          const SizedBox(height: 16),

          // FREE (AD) Green Button
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildActionButton(
                topColor: AppTheme.greenButtonTop,
                bottomColor: AppTheme.greenButtonBottom,
                onTap: () async {
                  SoundService.instance.playButtonTap();
                  final watched = await RewardedAdDialog.show(
                    context,
                    rewardLabel: '+1 ${boosterType.title}',
                  );
                  if (watched == true) {
                    store.acquireBooster(boosterType, viaAd: true);
                    if (context.mounted) Navigator.of(context).pop(true);
                  }
                },
                child: const OutlinedGameText(
                  'FREE',
                  fontSize: 24,
                  strokeColor: Color(0xFF1F660D),
                  strokeWidth: 4.0,
                ),
              ),
              Positioned(
                top: -10,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Text(
                    'AD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 100 Coins Blue Button
          _buildActionButton(
            topColor: AppTheme.blueButtonTop,
            bottomColor: AppTheme.blueButtonBottom,
            onTap: () {
              SoundService.instance.playButtonTap();
              if (store.coins >= boosterType.coinCost) {
                store.acquireBooster(boosterType, viaAd: false);
                Navigator.of(context).pop(true);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ShopScreen(store: store)),
                );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CoinIcon(size: 26),
                const SizedBox(width: 8),
                OutlinedGameText(
                  '${boosterType.coinCost}',
                  fontSize: 24,
                  strokeColor: const Color(0xFF0E4591),
                  strokeWidth: 4.0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustrationPreview() {
    switch (boosterType) {
      case BoosterType.drill:
        return Stack(
          alignment: Alignment.center,
          children: [
            // Row of 5 grey holes + drilled hole
            Positioned(
              top: 18,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  6,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: i == 0 ? const Color(0xFF8C929D) : AppTheme.holeEmpty,
                      shape: BoxShape.circle,
                      border: i == 0
                          ? Border.all(color: AppTheme.outlineDark, width: 1.5)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              bottom: 10,
              child: DrillBoosterIcon(size: 76),
            ),
          ],
        );
      case BoosterType.hammer:
        return const Center(child: HammerBoosterIcon(size: 76));
      case BoosterType.broom:
        return const Center(child: BroomBoosterIcon(size: 76));
    }
  }

  Widget _buildActionButton({
    required Color topColor,
    required Color bottomColor,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [topColor, bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: bottomColor.withValues(alpha: 0.45),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }

  Widget _buildBeginnerPromoCard(BuildContext context) {
    final bundle = ShopCatalog.beginnerBundle;
    return GestureDetector(
      onTap: () {
        SoundService.instance.playButtonTap();
        store.purchaseShopProduct(bundle);
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Beginner Bundle unlocked! +300 Coins & +1 All Boosters!'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: bundle.cardBottomColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.boosterYellowBorder, width: 2.5),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(26, 10, 12, 8),
                    color: bundle.cardTopColor,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Row(
                          children: [
                            CoinIcon(size: 28),
                            SizedBox(width: 4),
                            OutlinedGameText('300', fontSize: 20),
                          ],
                        ),
                        Row(
                          children: [
                            DrillBoosterIcon(size: 32),
                            OutlinedGameText('x1', fontSize: 16),
                          ],
                        ),
                        Row(
                          children: [
                            HammerBoosterIcon(size: 32),
                            OutlinedGameText('x1', fontSize: 16),
                          ],
                        ),
                        Row(
                          children: [
                            BroomBoosterIcon(size: 32),
                            OutlinedGameText('x1', fontSize: 16),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: OutlinedGameText(
                            'BEGINNER BUNDLE',
                            fontSize: 14,
                            strokeWidth: 3.0,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.greenButtonTop,
                                AppTheme.greenButtonBottom,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF1F660D), width: 1.5),
                          ),
                          child: OutlinedGameText(
                            bundle.priceLabel,
                            fontSize: 14,
                            strokeColor: const Color(0xFF1F660D),
                            strokeWidth: 2.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Corner LIMITED OFFER ribbon
              Positioned(
                top: 10,
                left: -26,
                child: Transform.rotate(
                  angle: -0.78,
                  child: Container(
                    width: 102,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    color: AppTheme.ribbonRed,
                    child: const Text(
                      'LIMITED\nOFFER',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
