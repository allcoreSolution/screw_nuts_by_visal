import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';

/// 3D Royal Golden-Framed 7-Day Streak Daily Reward Dialog
/// (Curved Blue Ribbon + Jeweled Crown, Glowing Claimed/Active Day Cards,
/// Radiant Day 7 Grand Card, Inset 3D Green Claim Button & Developer Credit).
class DailyRewardDialog extends StatelessWidget {
  final GameStore store;
  const DailyRewardDialog({super.key, required this.store});

  static Future<void> show(BuildContext context, GameStore store) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.68),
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
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: SingleChildScrollView(
              clipBehavior: Clip.none,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 368),
                child: Padding(
                  padding: const EdgeInsets.only(top: 34, right: 6, bottom: 8),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // 1. Main Golden-Framed Warm Ivory 3D Card Body
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFEA82), Color(0xFFF6B524), Color(0xFFD9800A)],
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
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(5.5),
                          padding: const EdgeInsets.fromLTRB(14, 42, 14, 14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFFDF6), Color(0xFFFFF6DE), Color(0xFFFFEFC9)],
                              stops: [0.0, 0.55, 1.0],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(22.5),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Subtitle
                              Text(
                                canClaim
                                    ? 'Come back every day for bigger rewards!'
                                    : 'Reward collected. See you tomorrow!',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF10386B),
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Subtle warm golden divider shine
                              Container(
                                width: 112,
                                height: 3,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFFFFC93B).withValues(alpha: 0.0),
                                      const Color(0xFFFFB71C),
                                      const Color(0xFFFFC93B).withValues(alpha: 0.0),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Row 1: DAY 1 - DAY 3
                              Row(
                                children: [
                                  for (int day = 1; day <= 3; day++) ...[
                                    if (day > 1) const SizedBox(width: 9),
                                    Expanded(
                                      child: _buildDayCard(
                                        day: day,
                                        claimed: day < current || (day == current && !canClaim),
                                        isToday: day == current && canClaim,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 11),

                              // Row 2: DAY 4 - DAY 6
                              Row(
                                children: [
                                  for (int day = 4; day <= 6; day++) ...[
                                    if (day > 4) const SizedBox(width: 9),
                                    Expanded(
                                      child: _buildDayCard(
                                        day: day,
                                        claimed: day < current || (day == current && !canClaim),
                                        isToday: day == current && canClaim,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 13),

                              // Row 3: Grand Centered Wide DAY 7 Card with Radiant Golden Sunburst
                              _buildDay7GrandCard(
                                claimed: 7 < current || (7 == current && !canClaim),
                                isToday: 7 == current && canClaim,
                              ),
                              const SizedBox(height: 16),

                              // Inset Golden-Beveled 3D Emerald-Green Action Button
                              _InsetGoldenGreenButton(
                                key: const Key('claim_daily_button'),
                                label: canClaim
                                    ? 'CLAIM +${GameStore.dailyRewards[current - 1]}'
                                    : 'COME BACK TOMORROW',
                                enabled: canClaim,
                                onTap: canClaim
                                    ? () {
                                        SoundService.instance.playButtonTap();
                                        store.claimDaily();
                                      }
                                    : null,
                              ),
                              const SizedBox(height: 10),

                              // Navy-Blue Branded Footer matching reference ("<> Developed by Vishal Chauhan")
                              const Row(
                                key: Key('daily_developer_credit'),
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.code_rounded,
                                    size: 14,
                                    color: Color(0xFF1D62C9),
                                  ),
                                  SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      kDeveloperCreditText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Color(0xFF123663),
                                        fontSize: 11.8,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 2. Overlapping Curved Royal-Blue Ribbon Banner + Jeweled Golden Crown
                      const Positioned(
                        top: -36,
                        left: 10,
                        right: 10,
                        child: _DailyRewardRibbonHeader(),
                      ),

                      // 3. Overlapping Glossy 3D Red Circular Close 'X' Button on Top-Right
                      Positioned(
                        top: -16,
                        right: -10,
                        child: _GlossyRedCloseButton(
                          key: const Key('daily_close_button'),
                          onTap: () {
                            SoundService.instance.playButtonTap();
                            Navigator.of(context).pop();
                          },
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

  Widget _buildDayCard({
    required int day,
    required bool claimed,
    required bool isToday,
  }) {
    final amount = GameStore.dailyRewards[day - 1];
    final showRays = claimed || isToday;

    final List<Color> outerGrad;
    final List<Color> innerGrad;
    final Color borderColor;
    final Color shadowColor;
    final List<Color> pillGrad;
    final Color pillStroke;

    if (claimed) {
      outerGrad = const [Color(0xFFA9FA34), Color(0xFF5AD414), Color(0xFF2EA108)];
      innerGrad = const [Color(0xFFF6FFE6), Color(0xFFE1FFB3), Color(0xFFCEFF82)];
      borderColor = const Color(0xFF238206);
      shadowColor = const Color(0xFF399E0D);
      pillGrad = const [Color(0xFF7BF22E), Color(0xFF36B00E)];
      pillStroke = const Color(0xFF185E04);
    } else if (isToday) {
      outerGrad = const [Color(0xFFFFEA66), Color(0xFFFFB71C), Color(0xFFDF7400)];
      innerGrad = const [Color(0xFFFFFDF0), Color(0xFFFFF0B8), Color(0xFFFFDE7A)];
      borderColor = const Color(0xFFB85B00);
      shadowColor = const Color(0xFFCC6C00);
      pillGrad = const [Color(0xFFFFC52E), Color(0xFFEB7B08)];
      pillStroke = const Color(0xFF7A3600);
    } else {
      outerGrad = const [Color(0xFFFFE796), Color(0xFFF7C95C), Color(0xFFE3A12B)];
      innerGrad = const [Color(0xFFFFFCEB), Color(0xFFFFF3CB), Color(0xFFFFE59E)];
      borderColor = const Color(0xFFD99422);
      shadowColor = const Color(0xFFCF8717);
      pillGrad = const [Color(0xFFFFBF2B), Color(0xFFEA840B)];
      pillStroke = const Color(0xFF8C4500);
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (showRays)
          Positioned(
            left: -18,
            right: -18,
            top: -18,
            bottom: -18,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CardSunburstGlowPainter(
                  rayColor: claimed
                      ? const Color(0xFFFFE970).withValues(alpha: 0.45)
                      : const Color(0xFFFFCF38).withValues(alpha: 0.48),
                ),
              ),
            ),
          ),
        Container(
          constraints: const BoxConstraints(minHeight: 102),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: outerGrad,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: claimed || isToday ? 2.2 : 1.5),
            boxShadow: [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.55),
                offset: const Offset(0, 3.6),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                offset: const Offset(0, 5),
                blurRadius: 6,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(2.8),
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: innerGrad,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Glossy Day Pill Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 2.5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: pillGrad,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'DAY $day',
                        style: TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.3,
                          shadows: [
                            Shadow(color: pillStroke, offset: const Offset(-1, -1)),
                            Shadow(color: pillStroke, offset: const Offset(1, -1)),
                            Shadow(color: pillStroke, offset: const Offset(-1, 1)),
                            Shadow(color: pillStroke, offset: const Offset(1, 1)),
                            Shadow(color: pillStroke, offset: const Offset(0, 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),

                // Center 3D Icon (Glossy Green Checkmark Circle OR Chunky 3D Star Coin)
                if (claimed)
                  const _GlossyCheckCircle(size: 38)
                else
                  const CoinIcon(size: 36),
                const SizedBox(height: 3),

                // Bottom Bold Dark-Brown Reward Amount
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$amount',
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4D2405),
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDay7GrandCard({
    required bool claimed,
    required bool isToday,
  }) {
    final amount = GameStore.dailyRewards[6];
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Radiant Golden Sunburst Glow behind Day 7 Grand Card
        Positioned(
          left: -48,
          right: -48,
          top: -22,
          bottom: -22,
          child: IgnorePointer(
            child: CustomPaint(
              painter: _CardSunburstGlowPainter(
                rayColor: const Color(0xFFFFD84D).withValues(alpha: 0.44),
              ),
            ),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 108, maxWidth: 214),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: claimed
                  ? const [Color(0xFFA9FA34), Color(0xFF5AD414), Color(0xFF2EA108)]
                  : const [Color(0xFFFFEA82), Color(0xFFF6B92C), Color(0xFFDB830A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: claimed
                  ? const Color(0xFF238206)
                  : (isToday ? const Color(0xFFB85B00) : const Color(0xFFD68A18)),
              width: isToday || claimed ? 2.4 : 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: (claimed ? const Color(0xFF2E8C08) : const Color(0xFFC7780C))
                    .withValues(alpha: 0.58),
                offset: const Offset(0, 4.2),
                blurRadius: 0,
              ),
              BoxShadow(
                color: const Color(0xFFFFC125).withValues(alpha: 0.30),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3.2),
            padding: const EdgeInsets.fromLTRB(12, 5, 12, 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: claimed
                    ? const [Color(0xFFF6FFE6), Color(0xFFDCFFA8)]
                    : const [Color(0xFFFFFDF2), Color(0xFFFFF2C4), Color(0xFFFFE294)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(16.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Centered DAY 7 Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2.5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: claimed
                          ? const [Color(0xFF7BF22E), Color(0xFF36B00E)]
                          : const [Color(0xFFFFC12B), Color(0xFFEB7E08)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Text(
                    'DAY 7',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.4,
                      shadows: [
                        Shadow(color: Color(0xFF7A3600), offset: Offset(-1, -1)),
                        Shadow(color: Color(0xFF7A3600), offset: Offset(1, -1)),
                        Shadow(color: Color(0xFF7A3600), offset: Offset(-1, 1)),
                        Shadow(color: Color(0xFF7A3600), offset: Offset(1, 1)),
                      ],
                    ),
                  ),
                ),

                // Side-by-side 3D Coin + Hammer (or Checkmark if claimed)
                const SizedBox(height: 4),
                if (claimed)
                  const _GlossyCheckCircle(size: 40)
                else
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CoinIcon(size: 38),
                      SizedBox(width: 12),
                      HammerBoosterIcon(size: 40),
                    ],
                  ),
                const SizedBox(height: 4),

                // Bold 500 label
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$amount',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4D2405),
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Overlapping Curved Royal-Blue Ribbon Banner + Jeweled Golden Royal Crown + Flanking Stars.
class _DailyRewardRibbonHeader extends StatelessWidget {
  const _DailyRewardRibbonHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Custom-painted blue ribbon tails, curved banner body, flanking golden stars & crown
          Positioned.fill(
            child: CustomPaint(painter: _BlueRibbonCrownPainter()),
          ),
          // Crisp golden-yellow 3D outlined 'DAILY REWARD' title inside the blue ribbon
          const Positioned(
            top: 23,
            left: 24,
            right: 24,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: OutlinedGameText(
                'DAILY REWARD',
                fontSize: 23,
                fillColor: Color(0xFFFFE53B),
                strokeColor: Color(0xFF6B2800),
                strokeWidth: 4.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueRibbonCrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w * 0.5;

    // 1. Warm golden aura behind top crown
    canvas.drawCircle(
      Offset(cx, 12),
      32,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.72),
            const Color(0xFFFFB703).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, 12), radius: 32)),
    );

    // 2. Folded ribbon tails on left & right
    final tailPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF1976F2), Color(0xFF0A43A8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 26, w, 40));
    final ribbonStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF072B70);

    final leftTail = Path()
      ..moveTo(cx - 108, 28)
      ..lineTo(cx - 146, 36)
      ..lineTo(cx - 134, 49)
      ..lineTo(cx - 144, 62)
      ..lineTo(cx - 102, 55)
      ..close();
    canvas.drawPath(leftTail, tailPaint);
    canvas.drawPath(leftTail, ribbonStroke);

    final rightTail = Path()
      ..moveTo(cx + 108, 28)
      ..lineTo(cx + 146, 36)
      ..lineTo(cx + 134, 49)
      ..lineTo(cx + 144, 62)
      ..lineTo(cx + 102, 55)
      ..close();
    canvas.drawPath(rightTail, tailPaint);
    canvas.drawPath(rightTail, ribbonStroke);

    // 3. Main curved Royal-Blue Ribbon Banner body
    final banner = Path()
      ..moveTo(cx - 122, 22)
      ..quadraticBezierTo(cx, 10, cx + 122, 22)
      ..lineTo(cx + 114, 57)
      ..quadraticBezierTo(cx, 48, cx - 114, 57)
      ..close();

    // Ribbon drop shadow
    canvas.drawPath(
      banner.shift(const Offset(0, 4)),
      Paint()..color = const Color(0xFF051C4D).withValues(alpha: 0.36),
    );
    // Ribbon fill gradient
    canvas.drawPath(
      banner,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF42AEFF), Color(0xFF1472E8), Color(0xFF0A47B5)],
          stops: [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(cx - 124, 10, 248, 52)),
    );
    // Crisp glossy top arc highlight inside ribbon
    final highlight = Path()
      ..moveTo(cx - 110, 24)
      ..quadraticBezierTo(cx, 14, cx + 110, 24)
      ..lineTo(cx + 107, 31)
      ..quadraticBezierTo(cx, 22, cx - 107, 31)
      ..close();
    canvas.drawPath(highlight, Paint()..color = Colors.white.withValues(alpha: 0.28));
    canvas.drawPath(banner, ribbonStroke);

    // 4. Flanking 3D Golden Stars at left & right ribbon tips
    _drawStar(canvas, Offset(cx - 139, 51), 10.5);
    _drawStar(canvas, Offset(cx + 139, 51), 10.5);

    // 5. Jeweled Golden Royal Crown perched atop center of ribbon
    const cw = 48.0;
    const ch = 26.0;
    final crownY = 17.0;
    final crown = Path()
      ..moveTo(cx - cw * 0.44, crownY + ch * 0.26)
      ..lineTo(cx - cw * 0.54, crownY - ch * 0.42)
      ..lineTo(cx - cw * 0.22, crownY - ch * 0.06)
      ..lineTo(cx, crownY - ch * 0.68)
      ..lineTo(cx + cw * 0.22, crownY - ch * 0.06)
      ..lineTo(cx + cw * 0.54, crownY - ch * 0.42)
      ..lineTo(cx + cw * 0.44, crownY + ch * 0.26)
      ..close();

    canvas.drawPath(
      crown,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF59D), Color(0xFFFFC11E), Color(0xFFE07A00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCenter(center: Offset(cx, crownY), width: cw, height: ch)),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF7A3500),
    );
    // Pearl tips
    for (final pt in [
      Offset(cx - cw * 0.54, crownY - ch * 0.46),
      Offset(cx, crownY - ch * 0.72),
      Offset(cx + cw * 0.54, crownY - ch * 0.46),
    ]) {
      canvas.drawCircle(pt, 3.0, Paint()..color = const Color(0xFFFFF9C4));
      canvas.drawCircle(
        pt,
        3.0,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = const Color(0xFF8C4500),
      );
    }
    // Center crimson diamond ruby jewel
    final ruby = Path()
      ..moveTo(cx, crownY - 6.5)
      ..lineTo(cx + 5.0, crownY - 1.0)
      ..lineTo(cx, crownY + 4.5)
      ..lineTo(cx - 5.0, crownY - 1.0)
      ..close();
    canvas.drawPath(ruby, Paint()..color = const Color(0xFFEF233C));
    canvas.drawPath(
      ruby,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF7A0714),
    );
  }

  void _drawStar(Canvas canvas, Offset c, double r) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * (math.pi / 5);
      final rad = i.isEven ? r : r * 0.48;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF59D), Color(0xFFFFBE18), Color(0xFFE67E00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF8C4500),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlossyRedCloseButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GlossyRedCloseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(2.8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFFFEA82), Color(0xFFE59412)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(color: const Color(0xFF8C4500), width: 1.8),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF8A1019),
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              offset: const Offset(0, 4),
              blurRadius: 7,
            ),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFFFF5C66), Color(0xFFE01B29), Color(0xFFAD0B18)],
              stops: [0.0, 0.55, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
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
                    color: Colors.white.withValues(alpha: 0.36),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const Icon(Icons.close_rounded, color: Colors.white, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlossyCheckCircle extends StatelessWidget {
  final double size;
  const _GlossyCheckCircle({this.size = 38});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF7AF235), Color(0xFF2CB510), Color(0xFF178006)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: const Color(0xFF145E04), width: 2.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF166905).withValues(alpha: 0.45),
            offset: const Offset(0, 2.2),
            blurRadius: 0,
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
            height: 7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.40),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: size * 0.68,
            shadows: const [
              Shadow(color: Color(0x990D4A02), offset: Offset(0, 1.5)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Inset Golden-Framed 3D Emerald-Green Pill Button matching the reference screenshot.
class _InsetGoldenGreenButton extends StatefulWidget {
  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  const _InsetGoldenGreenButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_InsetGoldenGreenButton> createState() => _InsetGoldenGreenButtonState();
}

class _InsetGoldenGreenButtonState extends State<_InsetGoldenGreenButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    final pressOffset = _pressed && active ? 2.5 : 0.0;

    return GestureDetector(
      onTapDown: active ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: active ? () => setState(() => _pressed = false) : null,
      onTapUp: active
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, pressOffset, 0),
        width: double.infinity,
        padding: const EdgeInsets.all(4.2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFEA78), Color(0xFFF6B524), Color(0xFFD9800A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFB35D00), width: 1.8),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA85600),
              offset: Offset(0, _pressed && active ? 1.5 : 4.2),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              offset: const Offset(0, 6),
              blurRadius: 8,
            ),
          ],
        ),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7AF22A), Color(0xFF28B510), Color(0xFF157E06)],
              stops: [0.0, 0.52, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFF145C05), width: 2.0),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glossy bright top highlight bar inside green pill
              Positioned(
                top: 3,
                left: 18,
                right: 18,
                height: 11,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0.06),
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
                child: OutlinedGameText(
                  widget.label,
                  fontSize: 17.5,
                  fillColor: Colors.white,
                  strokeColor: const Color(0xFF0A3A5C),
                  strokeWidth: 4.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints soft warm radial sunburst rays behind active / claimed / Day 7 reward cards.
class _CardSunburstGlowPainter extends CustomPainter {
  final Color rayColor;
  const _CardSunburstGlowPainter({required this.rayColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.max(size.width, size.height) * 0.56;

    // Soft radial golden glow
    canvas.drawCircle(
      center,
      maxR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            rayColor,
            rayColor.withValues(alpha: 0.0),
          ],
          stops: const [0.25, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: maxR)),
    );

    // Subtle sunlit rays radiating outward
    const rays = 14;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          rayColor.withValues(alpha: rayColor.a * 0.85),
          rayColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    for (int i = 0; i < rays; i++) {
      final a0 = (i / rays) * math.pi * 2;
      final a1 = a0 + (math.pi / rays) * 0.58;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + math.cos(a0) * maxR, center.dy + math.sin(a0) * maxR)
        ..lineTo(center.dx + math.cos(a1) * maxR, center.dy + math.sin(a1) * maxR)
        ..close();
      canvas.drawPath(path, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CardSunburstGlowPainter old) => old.rayColor != rayColor;
}
