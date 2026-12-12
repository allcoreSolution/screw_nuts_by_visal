import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/shop_catalog.dart';
import '../../models/game_models.dart';
import '../../services/purchase_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../screens/shop_screen.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import 'game_dialogs.dart';

/// Booster Unlock / Purchase Popup matching the Drill reference screenshot:
/// Top-left Coin Pill | Crisp White Card (DRILL + Live-Action Drill Illustration + Add a hole +
/// 3D Green FREE/AD + 3D Blue 100 Coins) | Bottom Golden & Lavender BEGINNER BUNDLE Promo Card.
class BoosterPurchaseModal extends StatefulWidget {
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
      barrierColor: Colors.black.withValues(alpha: 0.74),
      builder: (_) => BoosterPurchaseModal(
        store: store,
        boosterType: boosterType,
      ),
    );
  }

  @override
  State<BoosterPurchaseModal> createState() => _BoosterPurchaseModalState();
}

class _BoosterPurchaseModalState extends State<BoosterPurchaseModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introCtrl;

  GameStore get store => widget.store;
  BoosterType get boosterType => widget.boosterType;

  @override
  void initState() {
    super.initState();
    // Finite intro burst animation (vibrates drill & pops rubble chips without blocking pumpAndSettle)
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
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Stack(
              children: [
                // Top-left Coins Balance Pill
                Positioned(
                  top: 12,
                  left: 14,
                  child: GestureDetector(
                    key: const Key('booster_modal_coins_pill'),
                    onTap: () {
                      SoundService.instance.playButtonTap();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => ShopScreen(store: store)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(5, 3.5, 13, 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF231F1D),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white, width: 2.3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const CoinIcon(size: 25),
                              Positioned(
                                bottom: -2,
                                right: -3,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4CD92A),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF19660E),
                                      width: 1.2,
                                    ),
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

                // Center Main Card + Beginner Bundle Promo Card
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 344),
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
      key: Key('booster_modal_card_${boosterType.name}'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row: Centered Bold Title & Top-Right Thick Grey X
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
                key: const Key('booster_modal_close_btn'),
                onTap: () {
                  SoundService.instance.playButtonTap();
                  Navigator.of(context).pop(false);
                },
                child: const Icon(
                  Icons.close_rounded,
                  size: 30,
                  color: Color(0xFF9EA4AE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Live-Action Illustration Preview Card
          Container(
            key: Key('booster_preview_${boosterType.name}'),
            width: double.infinity,
            height: 124,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E6EC), width: 1.6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.5),
              child: AnimatedBuilder(
                animation: _introCtrl,
                builder: (context, _) => _buildIllustrationPreview(_introCtrl.value),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Subtitle ("Add a hole" / "Smash a glass" / "Clear waiting holes")
          Text(
            boosterType.subtitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.outlineDark,
            ),
          ),
          const SizedBox(height: 16),

          // 3D Green FREE Button + Overlapping Floating Blue AD Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Pressable3DActionButton(
                key: const Key('booster_free_ad_btn'),
                topColor: const Color(0xFF56CF17),
                bottomColor: const Color(0xFF39A908),
                lipColor: const Color(0xFF247404),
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
                  strokeColor: Color(0xFF1F5E0C),
                  strokeWidth: 4.2,
                ),
              ),
              Positioned(
                top: -11,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2.5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF29A8FF), Color(0xFF117CE3)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 2.4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.20),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Text(
                    'AD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3D Blue 100 Coins Button
          _Pressable3DActionButton(
            key: const Key('booster_buy_coins_btn'),
            topColor: const Color(0xFF2196F3),
            bottomColor: const Color(0xFF1475E2),
            lipColor: const Color(0xFF0C4FA3),
            onTap: () {
              SoundService.instance.playButtonTap();
              if (store.coins >= boosterType.coinCost) {
                store.acquireBooster(boosterType, viaAd: false);
                Navigator.of(context).pop(true);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ShopScreen(store: store)),
                );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CoinIcon(size: 27),
                const SizedBox(width: 8),
                OutlinedGameText(
                  '${boosterType.coinCost}',
                  fontSize: 24,
                  strokeColor: const Color(0xFF0E3D82),
                  strokeWidth: 4.2,
                ),
              ],
            ),
          ),
          const DeveloperCreditBadge(
            key: Key('booster_developer_credit'),
            variant: DeveloperCreditVariant.subtle,
            padding: EdgeInsets.only(top: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustrationPreview(double introT) {
    switch (boosterType) {
      case BoosterType.drill:
        return CustomPaint(
          painter: _DrillActionPreviewPainter(progress: introT),
          child: const SizedBox.expand(),
        );
      case BoosterType.hammer:
        return CustomPaint(
          painter: _HammerActionPreviewPainter(progress: introT),
          child: const SizedBox.expand(),
        );
      case BoosterType.broom:
        return CustomPaint(
          painter: _BroomActionPreviewPainter(progress: introT),
          child: const SizedBox.expand(),
        );
    }
  }

  Widget _buildBeginnerPromoCard(BuildContext context) {
    final bundle = ShopCatalog.beginnerBundle;
    return GestureDetector(
      key: const Key('beginner_bundle_promo_card'),
      onTap: () async {
        SoundService.instance.playButtonTap();
        final messenger = ScaffoldMessenger.of(context);
        final nav = Navigator.of(context);
        final ok = await PurchaseService.instance.buy(bundle);
        if (!ok) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Purchase unavailable right now. Please try again later.'),
            ),
          );
          return;
        }
        store.purchaseShopProduct(bundle);
        if (context.mounted) {
          nav.pop(true);
        }
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Beginner Bundle unlocked! +300 Coins & +1 All Boosters!'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFDE66), Color(0xFFF6C136), Color(0xFFE7A219)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFF8C6206), width: 2.4),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF734D04),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              offset: const Offset(0, 7),
              blurRadius: 12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.5),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Upper Lavender-Purple Sparkling Showcase Panel
                  Container(
                    margin: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                    padding: const EdgeInsets.fromLTRB(26, 8, 10, 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB388FF), Color(0xFF9F6CFF)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 1. Stacked Coin Pile + 300
                        const _BundleRewardColumn(
                          icon: _StackedCoinsPileIcon(size: 52),
                          label: '300',
                          labelSize: 20,
                        ),
                        // 2. Angled Drill + x1
                        _BundleRewardColumn(
                          icon: Transform.rotate(
                            angle: 0.42,
                            child: const DrillBoosterIcon(size: 40),
                          ),
                          label: 'x1',
                        ),
                        // 3. Angled Hammer + x1
                        _BundleRewardColumn(
                          icon: Transform.rotate(
                            angle: -0.15,
                            child: const HammerBoosterIcon(size: 40),
                          ),
                          label: 'x1',
                        ),
                        // 4. Angled Broom + x1
                        _BundleRewardColumn(
                          icon: Transform.rotate(
                            angle: 0.14,
                            child: const BroomBoosterIcon(size: 40),
                          ),
                          label: 'x1',
                        ),
                      ],
                    ),
                  ),

                  // Bottom Golden Bar: BEGINNER BUNDLE + 3D Green ₹100.00 Price Pill
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 7, 10, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: OutlinedGameText(
                            'BEGINNER BUNDLE',
                            fontSize: 15,
                            strokeColor: Color(0xFF472F03),
                            strokeWidth: 3.4,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5.5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF60D926), Color(0xFF33A60A)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF1A5E08), width: 1.8),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF1A5E08),
                                offset: Offset(0, 2.2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: OutlinedGameText(
                            bundle.priceLabel,
                            fontSize: 14.5,
                            strokeColor: const Color(0xFF165206),
                            strokeWidth: 2.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Diagonal Red LIMITED OFFER Ribbon on Top-Left Corner
              Positioned(
                top: 12,
                left: -28,
                child: Transform.rotate(
                  angle: -0.78,
                  child: Container(
                    width: 108,
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF5263), Color(0xFFD61A31)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          offset: const Offset(0, 2),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                    child: const Text(
                      'LIMITED\nOFFER',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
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

class _BundleRewardColumn extends StatelessWidget {
  final Widget icon;
  final String label;
  final double labelSize;

  const _BundleRewardColumn({
    required this.icon,
    required this.label,
    this.labelSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(
            bottom: -2,
            child: OutlinedGameText(
              label,
              fontSize: labelSize,
              strokeColor: const Color(0xFF3E2659),
              strokeWidth: 3.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chunky 3D glossy pressable action button for FREE (AD) & 100 Coins.
class _Pressable3DActionButton extends StatefulWidget {
  final Color topColor;
  final Color bottomColor;
  final Color lipColor;
  final VoidCallback onTap;
  final Widget child;

  const _Pressable3DActionButton({
    super.key,
    required this.topColor,
    required this.bottomColor,
    required this.lipColor,
    required this.onTap,
    required this.child,
  });

  @override
  State<_Pressable3DActionButton> createState() => _Pressable3DActionButtonState();
}

class _Pressable3DActionButtonState extends State<_Pressable3DActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final lip = _pressed ? 1.5 : 4.5;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _pressed ? 2.8 : 0.0, 0),
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.topColor, widget.bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: widget.lipColor,
              offset: Offset(0, lip),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              offset: Offset(0, lip + 2.5),
              blurRadius: 6,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              left: 12,
              right: 12,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.34),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            widget.child,
          ],
        ),
      ),
    );
  }
}

/// Custom-painted stacked golden coin pile with twinkling white sparkles for Beginner Bundle.
class _StackedCoinsPileIcon extends StatelessWidget {
  final double size;
  const _StackedCoinsPileIcon({this.size = 50});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.18,
      height: size * 0.88,
      child: CustomPaint(painter: _StackedCoinsPilePainter()),
    );
  }
}

class _StackedCoinsPilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Back cylinder coin stack
    final cx = size.width * 0.48;
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.64 - i * 0.14);
      _drawFlatCoin(canvas, Offset(cx, y), size.width * 0.24, size.height * 0.16);
    }
    // Left foreground leaning coin
    _drawStandingCoin(canvas, Offset(size.width * 0.24, size.height * 0.62), size.width * 0.19);
    // Right foreground leaning coin
    _drawStandingCoin(canvas, Offset(size.width * 0.74, size.height * 0.56), size.width * 0.20);

    // Crisp white 4-point sparkles
    _drawSparkle(canvas, Offset(size.width * 0.18, size.height * 0.22), 5.0);
    _drawSparkle(canvas, Offset(size.width * 0.80, size.height * 0.20), 4.2);
    _drawSparkle(canvas, Offset(size.width * 0.52, size.height * 0.12), 4.6);
  }

  void _drawFlatCoin(Canvas canvas, Offset c, double rx, double ry) {
    final rimRect = Rect.fromCenter(center: Offset(c.dx, c.dy + 3), width: rx * 2, height: ry * 2);
    final topRect = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    canvas.drawOval(rimRect, Paint()..color = const Color(0xFFD98400));
    canvas.drawOval(
      topRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF6A0), Color(0xFFFFCA28)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(topRect),
    );
    canvas.drawOval(
      topRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF9C5500),
    );
  }

  void _drawStandingCoin(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      Offset(c.dx, c.dy + 2.2),
      r,
      Paint()..color = const Color(0xFFC46D00),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFEB8C00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF8C4600),
    );
    canvas.drawCircle(
      c,
      r * 0.68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFD97C00).withValues(alpha: 0.6),
    );
  }

  void _drawSparkle(Canvas canvas, Offset c, double r) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Live-Action Drill Illustration matching the uploaded reference screenshot:
/// 5 waiting holes on the right + actively drilled jagged crater on the left with flying grey
/// concrete chips & dust + angled 3D red cordless drill pressing directly into the new hole!
class _DrillActionPreviewPainter extends CustomPainter {
  final double progress;

  const _DrillActionPreviewPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final holeY = h * 0.25;
    final holeR = (h * 0.082).clamp(8.5, 11.5);
    const holeSpacingFactor = 0.116;
    final firstHoleX = w * 0.23;

    // 1. Five intact grey waiting holes on the right
    for (int i = 1; i <= 5; i++) {
      final hx = firstHoleX + i * (w * holeSpacingFactor);
      canvas.drawCircle(
        Offset(hx, holeY),
        holeR,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0.25, 0.30),
            radius: 0.9,
            colors: [Color(0xFFA7AFBC), Color(0xFF87909E)],
          ).createShader(Rect.fromCircle(center: Offset(hx, holeY), radius: holeR)),
      );
      canvas.drawCircle(
        Offset(hx, holeY),
        holeR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = const Color(0xFF7B8392).withValues(alpha: 0.45),
      );
    }

    // 2. Actively drilled leftmost jagged crater hole (index 0)
    final target = Offset(firstHoleX, holeY);
    final craterPath = Path();
    const jaggedCount = 14;
    for (int i = 0; i < jaggedCount; i++) {
      final a = (i / jaggedCount) * math.pi * 2;
      final r = holeR * (i.isEven ? 1.48 : 1.08);
      final pt = Offset(target.dx + math.cos(a) * r, target.dy + math.sin(a) * r);
      if (i == 0) {
        craterPath.moveTo(pt.dx, pt.dy);
      } else {
        craterPath.lineTo(pt.dx, pt.dy);
      }
    }
    craterPath.close();
    canvas.drawPath(craterPath, Paint()..color = const Color(0xFFB5BCC7));
    canvas.drawPath(
      craterPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF6B7380),
    );
    // Dark recessed drilled pit inside crater
    canvas.drawCircle(target, holeR * 0.85, Paint()..color = const Color(0xFF737C8A));
    canvas.drawCircle(
      Offset(target.dx - 1.5, target.dy - 1.5),
      holeR * 0.56,
      Paint()..color = const Color(0xFF565E6B),
    );

    // 3. Flying angular concrete/stone rubble chips & dust around the drilled crater
    final chipBurst = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final chips = [
      (const Offset(-16, 6), 4.2, 0.4),
      (const Offset(-12, 16), 3.4, -0.5),
      (const Offset(-20, -4), 2.8, 0.8),
      (const Offset(-5, 22), 3.2, 0.2),
      (const Offset(6, 20), 3.8, -0.3),
      (const Offset(10, 44), 4.4, 0.7),
      (const Offset(18, 66), 3.6, -0.6),
      (const Offset(34, 80), 4.8, 0.3),
      (const Offset(26, 72), 2.5, 0.1),
    ];
    final chipFill = Paint()..color = const Color(0xFF838B99);
    final chipStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFF3E4552);
    for (final chip in chips) {
      final pos = target + chip.$1 * (0.72 + 0.28 * chipBurst);
      final r = chip.$2;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(chip.$3 + progress * 0.35);
      final poly = Path()
        ..moveTo(-r, -r * 0.4)
        ..lineTo(r * 0.2, -r)
        ..lineTo(r, r * 0.3)
        ..lineTo(-r * 0.2, r * 0.9)
        ..close();
      canvas.drawPath(poly, chipFill);
      canvas.drawPath(poly, chipStroke);
      canvas.restore();
    }

    // 4. Chunky 3D Angled Red Cordless Drill pressing directly into the leftmost crater!
    final buzzPhase = progress < 0.96 ? math.sin(progress * math.pi * 14) : 0.0;
    final buzzX = buzzPhase * 1.4;
    final buzzY = buzzPhase * 0.8;

    canvas.save();
    // Anchor at the drill bit tip directly inside the crater
    canvas.translate(target.dx + 4 + buzzX, target.dy + 3 + buzzY);
    canvas.rotate(0.50); // ~29 degrees angled cleanly downward-right like screenshot!

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF2B2420);

    // 4a. Metallic spiral drill bit extending from tip (0,0) to chuck (22, 0)
    final bitRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, -3.4, 24, 6.8),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      bitRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF1F5F9), Color(0xFFB0BAC9), Color(0xFF64748B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bitRect.outerRect),
    );
    canvas.drawRRect(bitRect, outline);
    // Spiral flutes on bit
    final flute = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 1.4;
    for (double x = 5; x <= 18; x += 5) {
      canvas.drawLine(Offset(x, -3), Offset(x + 3, 3), flute);
    }

    // 4b. Angled red pistol handle extending down-back from motor
    final handlePath = Path()
      ..moveTo(56, 12)
      ..lineTo(72, 12)
      ..lineTo(66, 48)
      ..quadraticBezierTo(64, 54, 55, 53)
      ..lineTo(44, 50)
      ..quadraticBezierTo(39, 48, 42, 42)
      ..lineTo(50, 18)
      ..close();
    canvas.drawPath(
      handlePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF4D5A), Color(0xFFD91E36)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(40, 12, 34, 42)),
    );
    canvas.drawPath(handlePath, outline);

    // Dark charcoal trigger under body
    final triggerPath = Path()
      ..moveTo(47, 15)
      ..lineTo(53, 16)
      ..lineTo(49, 27)
      ..lineTo(44, 25)
      ..close();
    canvas.drawPath(triggerPath, Paint()..color = const Color(0xFF2B2420));

    // 4c. Ribbed silver metallic nose cone / chuck collar
    final nosePath = Path()
      ..moveTo(21, -9)
      ..lineTo(42, -14)
      ..lineTo(42, 14)
      ..lineTo(21, 9)
      ..close();
    canvas.drawPath(
      nosePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE2E8F0), Color(0xFF94A3B8), Color(0xFF64748B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(21, -14, 21, 28)),
    );
    canvas.drawPath(nosePath, outline);
    canvas.drawLine(
      const Offset(31, -11),
      const Offset(31, 11),
      Paint()
        ..color = const Color(0xFF475569)
        ..strokeWidth = 1.6,
    );

    // 4d. Chunky 3D glossy red motor housing body
    final bodyRRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(39, -16, 46, 32),
      topLeft: const Radius.circular(6),
      bottomLeft: const Radius.circular(6),
      topRight: const Radius.circular(15),
      bottomRight: const Radius.circular(15),
    );
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF616E), Color(0xFFEB283B), Color(0xFFB81426)],
          stops: [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bodyRRect.outerRect),
    );
    // Crisp top specular gloss highlight on red body
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(44, -12.5, 34, 5.5), const Radius.circular(3)),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawRRect(bodyRRect, outline);

    // Dark rear motor cooling vent louvers
    final ventPaint = Paint()
      ..color = const Color(0xFF2B2420)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final y = -6.0 + i * 6.0;
      canvas.drawLine(Offset(60, y), Offset(76, y), ventPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DrillActionPreviewPainter old) => old.progress != progress;
}

/// Shattering Sky-Blue Glass Square + 3 Colored Screws + Cartoon Claw Hammer Preview
/// matching the uploaded Hammer modal reference screenshot.
class _HammerActionPreviewPainter extends CustomPainter {
  final double progress;
  const _HammerActionPreviewPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.49;
    final cy = size.height * 0.51;
    final strikeT = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final burst = 0.35 + 0.65 * Curves.easeOutBack.transform(progress.clamp(0.0, 1.0)).clamp(0.0, 1.08);

    final glassOutline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF1F2A37);

    final glassFill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7FD4FF), Color(0xFF53B8FA), Color(0xFF3DA3F5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 116, height: 102));

    // 1. Six interlocking shattering blue glass chunks radiating outward from impact center
    final chunks = <(List<Offset>, Offset)>[
      // Top-left corner chunk (holds Orange screw)
      (
        [
          const Offset(-46, -42),
          const Offset(-20, -42),
          const Offset(-8, -10),
          const Offset(-42, -8),
          const Offset(-46, -18),
        ],
        const Offset(-2.6, -2.4),
      ),
      // Top-center-right chunk
      (
        [
          const Offset(-16, -42),
          const Offset(24, -42),
          const Offset(10, -8),
          const Offset(-5, -12),
        ],
        const Offset(0.5, -2.8),
      ),
      // Far right chunk (behind hammer head)
      (
        [
          const Offset(28, -42),
          const Offset(46, -42),
          const Offset(46, 36),
          const Offset(36, 40),
          const Offset(14, 4),
          const Offset(16, -12),
        ],
        const Offset(3.2, -0.6),
      ),
      // Left flying shard bar
      (
        [
          const Offset(-54, -4),
          const Offset(-14, -4),
          const Offset(-18, 12),
          const Offset(-52, 16),
        ],
        const Offset(-4.5, 0.8),
      ),
      // Bottom-left chunk (holds Purple screw)
      (
        [
          const Offset(-44, 16),
          const Offset(-12, 8),
          const Offset(-6, 42),
          const Offset(-40, 42),
          const Offset(-44, 34),
        ],
        const Offset(-2.4, 2.8),
      ),
      // Bottom-center & bottom-right shards (holds Gold screw)
      (
        [
          const Offset(-2, 12),
          const Offset(16, 8),
          const Offset(36, 42),
          const Offset(6, 42),
        ],
        const Offset(2.2, 3.0),
      ),
      // Small lower-center flying triangle shard
      (
        [
          const Offset(-3, 18),
          const Offset(6, 46),
          const Offset(-12, 46),
        ],
        const Offset(-0.5, 4.0),
      ),
    ];

    for (final chunk in chunks) {
      final shift = chunk.$2 * burst;
      final pts = chunk.$1;
      final path = Path()..moveTo(cx + pts.first.dx + shift.dx, cy + pts.first.dy + shift.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(cx + pts[i].dx + shift.dx, cy + pts[i].dy + shift.dy);
      }
      path.close();
      canvas.drawPath(path, glassFill);

      // Subtle glossy white reflection stripe across each glass chunk
      canvas.save();
      canvas.clipPath(path);
      canvas.drawLine(
        Offset(cx - 50, cy - 30),
        Offset(cx + 42, cy + 32),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..strokeWidth = 10,
      );
      canvas.restore();

      canvas.drawPath(path, glassOutline);
    }

    // Subtle circular empty glass screw holes on upper chunks
    final holeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(cx - 2, cy - 22), 7.0, holeStroke);
    canvas.drawCircle(Offset(cx + 31, cy - 28), 6.2, holeStroke);

    // 2. Three Chunky Colored Cartoon Screws on the Shattering Glass Plate
    _drawPreviewScrew(
      canvas,
      Offset(cx - 32 - 1.5 * burst, cy - 27 - 1.5 * burst),
      11.0,
      const Color(0xFFFF8C2B),
      const Color(0xFFE05D0A),
      const Color(0xFF7A2D00),
    );
    _drawPreviewScrew(
      canvas,
      Offset(cx - 19 - 1.2 * burst, cy + 20 + 1.8 * burst),
      11.0,
      const Color(0xFFAB5CFF),
      const Color(0xFF7A2EE0),
      const Color(0xFF3E1075),
    );
    _drawPreviewScrew(
      canvas,
      Offset(cx + 21 + 1.5 * burst, cy + 29 + 2.0 * burst),
      10.5,
      const Color(0xFFFFD84D),
      const Color(0xFFF5A60A),
      const Color(0xFF7A4800),
    );

    // 3. Bright White Starburst Impact Flash + Spiderweb Cracks at Center
    final impact = Offset(cx - 2, cy - 1);
    final flashPath = Path();
    const rays = 12;
    for (int i = 0; i < rays; i++) {
      final a = (i / rays) * math.pi * 2;
      final r = (i.isEven ? 18.0 : 7.5) * (0.75 + 0.25 * burst);
      final pt = Offset(impact.dx + math.cos(a) * r, impact.dy + math.sin(a) * r);
      if (i == 0) {
        flashPath.moveTo(pt.dx, pt.dy);
      } else {
        flashPath.lineTo(pt.dx, pt.dy);
      }
    }
    flashPath.close();
    canvas.drawPath(flashPath, Paint()..color = Colors.white.withValues(alpha: 0.95));

    final crackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final delta in const [
      Offset(-28, -14),
      Offset(-12, -26),
      Offset(-30, 8),
      Offset(12, 24),
      Offset(-6, 26),
    ]) {
      canvas.drawLine(impact, impact + delta * strikeT, crackPaint);
    }

    // 4. Detailed Cartoon Claw Hammer striking the center from the right
    canvas.save();
    canvas.translate(cx + 26, cy - 14);
    // Smooth wind-up into crisp impact angle (-0.68 rad)
    final swingAngle = -0.35 - 0.33 * strikeT;
    canvas.rotate(swingAngle);

    final hOutline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF231F1D);

    // 4a. Orange wooden upper shaft
    final shaftRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-6, 4, 12, 34),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      shaftRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF9A3B), Color(0xFFEB6A14)],
        ).createShader(shaftRect.outerRect),
    );
    canvas.drawRRect(shaftRect, hOutline);

    // 4b. Orange rounded butt cap at bottom of handle
    final capRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-7.5, 56, 15, 11),
      const Radius.circular(6),
    );
    canvas.drawRRect(capRect, Paint()..color = const Color(0xFFF57C1F));
    canvas.drawRRect(capRect, hOutline);

    // 4c. Chunky dark charcoal rubber grip
    final gripRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-8.5, 29, 17, 32),
      const Radius.circular(6.5),
    );
    canvas.drawRRect(
      gripRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF474E59), Color(0xFF23272E)],
        ).createShader(gripRect.outerRect),
    );
    // Subtle grip highlight stripe
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-5, 33, 3.5, 23), const Radius.circular(2)),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawRRect(gripRect, hOutline);

    // 4d. Curved glossy steel Claw Hammer Head
    final headPath = Path()
      ..moveTo(-24, -12)
      ..lineTo(-10, -12)
      ..quadraticBezierTo(-4, -16, 6, -15)
      ..quadraticBezierTo(18, -14, 24, -2)
      ..quadraticBezierTo(17, -6, 10, -4)
      ..lineTo(8, 6)
      ..lineTo(-10, 6)
      ..lineTo(-12, 9)
      ..lineTo(-24, 9)
      ..quadraticBezierTo(-28, -1.5, -24, -12)
      ..close();
    canvas.drawPath(
      headPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE2ECF5), Color(0xFFA2B5C7), Color(0xFF72869A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(-28, -16, 54, 28)),
    );
    // Top metallic specular highlight
    canvas.drawLine(
      const Offset(-18, -9),
      const Offset(8, -11),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(headPath, hOutline);

    // Strike face collar seam line
    canvas.drawLine(
      const Offset(-12, -11),
      const Offset(-12, 8),
      Paint()
        ..color = const Color(0xFF475569)
        ..strokeWidth = 1.6,
    );

    canvas.restore();
  }

  void _drawPreviewScrew(
    Canvas canvas,
    Offset c,
    double r,
    Color light,
    Color base,
    Color dark,
  ) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [light, base],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..color = dark,
    );
    final cross = Paint()
      ..color = dark
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - r * 0.42, c.dy), Offset(c.dx + r * 0.42, c.dy), cross);
    canvas.drawLine(Offset(c.dx, c.dy - r * 0.42), Offset(c.dx, c.dy + r * 0.42), cross);
  }

  @override
  bool shouldRepaint(covariant _HammerActionPreviewPainter old) => old.progress != progress;
}

class _BroomActionPreviewPainter extends CustomPainter {
  final double progress;
  const _BroomActionPreviewPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cy = size.height * 0.56;
    final sweep = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));

    // Row of 5 waiting holes
    for (int i = 0; i < 5; i++) {
      final hx = w * (0.20 + i * 0.15);
      canvas.drawCircle(
        Offset(hx, cy + 16),
        10,
        Paint()..color = const Color(0xFF98A0AD),
      );
    }

    // Sweeping cartoon broom angled over the holes
    canvas.save();
    canvas.translate(w * (0.34 + sweep * 0.24), cy - 8);
    canvas.rotate(-0.35 + math.sin(sweep * math.pi) * 0.22);
    // Blue handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -36, 10, 34), const Radius.circular(5)),
      Paint()..color = const Color(0xFF2196F3),
    );
    // Golden bristles fan
    final fan = Path()
      ..moveTo(-12, -4)
      ..lineTo(12, -4)
      ..lineTo(22, 24)
      ..lineTo(-22, 24)
      ..close();
    canvas.drawPath(fan, Paint()..color = const Color(0xFFFFC107));
    canvas.drawPath(
      fan,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xFF6B3409),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BroomActionPreviewPainter old) => old.progress != progress;
}
