import 'package:flutter/material.dart';
import '../../data/shop_catalog.dart';
import '../../models/game_models.dart';
import '../../services/purchase_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';

/// In-Game Shop Screen matching Reference Screenshots 7–11 (Striped Awning + 4 Bundles + 6 Coin Packs).
class ShopScreen extends StatelessWidget {
  final GameStore store;

  const ShopScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.boardCreamBg,
          body: Column(
            children: [
              // Striped Red & Cream Awning Header
              _buildAwningHeader(context),

              // Scrollable Bundles + Coin Packs Catalog
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                  children: [
                    for (final bundle in ShopCatalog.bundles) ...[
                      _buildBundleCard(context, bundle),
                      const SizedBox(height: 12),
                    ],
                    for (final pack in ShopCatalog.coinPacks) ...[
                      _buildCoinPackRow(context, pack),
                      const SizedBox(height: 10),
                    ],
                    const DeveloperCreditBadge(
                      key: Key('shop_developer_credit'),
                      variant: DeveloperCreditVariant.pill,
                      padding: EdgeInsets.only(top: 6, bottom: 4),
                    ),
                  ],
                ),
              ),

              // Bottom Banner Ad Strip
              _buildBannerAdStrip(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAwningHeader(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: topPad + 74,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ShopAwningPainter()),
          ),
          Positioned(
            top: topPad + 10,
            left: 14,
            right: 14,
            child: Row(
              children: [
                // Coin Balance Pill
                Container(
                  padding: const EdgeInsets.fromLTRB(5, 4, 12, 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF423732),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CoinIcon(size: 22),
                      const SizedBox(width: 6),
                      Text(
                        '${store.coins}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                // Center SHOP Title
                const Expanded(
                  child: Center(
                    child: OutlinedGameText(
                      'SHOP',
                      fontSize: 28,
                      strokeWidth: 4.5,
                    ),
                  ),
                ),

                // Close X Circle Button
                GestureDetector(
                  onTap: () {
                    SoundService.instance.playButtonTap();
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppTheme.outlineDark,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBundleCard(BuildContext context, ShopProduct product) {
    final isSpecial = product.id == 'bundle_beginner';
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: product.cardBottomColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSpecial ? const Color(0xFF8C6500) : const Color(0xFF3E6CA8),
            width: 2.5,
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                // Top Items Showcase Container
                Container(
                  margin: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                  decoration: BoxDecoration(
                    color: product.cardTopColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Coin Stack + Amount
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CoinIcon(size: 46),
                              const SizedBox(height: 2),
                              OutlinedGameText(
                                '${product.coins}',
                                fontSize: 22,
                                strokeWidth: 4.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Drill
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const DrillBoosterIcon(size: 44),
                              OutlinedGameText(
                                'x${product.drills}',
                                fontSize: 18,
                                strokeWidth: 3.5,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Hammer
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const HammerBoosterIcon(size: 44),
                              OutlinedGameText(
                                'x${product.hammers}',
                                fontSize: 18,
                                strokeWidth: 3.5,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Broom
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const BroomBoosterIcon(size: 44),
                              OutlinedGameText(
                                'x${product.brooms}',
                                fontSize: 18,
                                strokeWidth: 3.5,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Title & Price Button Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: OutlinedGameText(
                              product.title,
                              fontSize: 18,
                              strokeWidth: 3.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildPriceButton(context, product),
                    ],
                  ),
                ),
              ],
            ),

            // Diagonal Corner Ribbon (LIMITED OFFER / POPULAR)
            if (product.ribbonText != null)
              Positioned(
                top: 14,
                left: -28,
                child: Transform.rotate(
                  angle: -0.78,
                  child: Container(
                    width: 112,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    color: AppTheme.ribbonRed,
                    child: Text(
                      product.ribbonText!.replaceAll(' ', '\n'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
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
    );
  }

  Widget _buildCoinPackRow(BuildContext context, ShopProduct pack) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9AC5F8), Color(0xFF6DA6EB)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF3E6CA8), width: 2.2),
      ),
      child: Row(
        children: [
          const CoinIcon(size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: OutlinedGameText(
                  pack.title,
                  fontSize: 24,
                  strokeWidth: 4.0,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildPriceButton(context, pack),
        ],
      ),
    );
  }

  Widget _buildPriceButton(BuildContext context, ShopProduct product) {
    return GestureDetector(
      onTap: () => _handleBuy(context, product),
      child: Container(
        constraints: const BoxConstraints(minWidth: 96),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.greenButtonTop, AppTheme.greenButtonBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1F660D), width: 2.0),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1F660D).withValues(alpha: 0.35),
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: OutlinedGameText(
              product.priceLabel,
              fontSize: 17,
              strokeColor: const Color(0xFF1F660D),
              strokeWidth: 3.2,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleBuy(BuildContext context, ShopProduct product) async {
    SoundService.instance.playButtonTap();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await PurchaseService.instance.buy(product);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Purchase unavailable right now. Please try again later.')),
      );
      return;
    }
    store.purchaseShopProduct(product);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          product.isBundle
              ? 'Purchased ${product.title}! +${product.coins} Coins & Boosters added!'
              : 'Purchased +${product.coins} Coins!',
        ),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildBannerAdStrip() {
    return Container(
      width: double.infinity,
      height: 50,
      color: const Color(0xFFE6DCC4),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD5C8AA)),
        ),
        alignment: Alignment.center,
        child: const Text(
          'OnScrewNuts • $kDeveloperCreditText',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF5D4A35),
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

/// Paints the classic red-and-cream scalloped shop awning header.
class _ShopAwningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const stripeCount = 7;
    final stripeW = size.width / stripeCount;
    final bodyH = size.height - 14;

    for (int i = 0; i < stripeCount; i++) {
      final isRed = i.isEven;
      final paint = Paint()
        ..color = isRed ? AppTheme.shopAwningRed : AppTheme.shopAwningCream;

      // Vertical stripe
      canvas.drawRect(
        Rect.fromLTWH(i * stripeW, 0, stripeW + 0.5, bodyH),
        paint,
      );

      // Scalloped semi-circle bottom
      final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.12);
      canvas.drawCircle(
        Offset(i * stripeW + stripeW / 2, bodyH + 2),
        stripeW / 2,
        shadowPaint,
      );
      canvas.drawCircle(
        Offset(i * stripeW + stripeW / 2, bodyH - 1),
        stripeW / 2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
