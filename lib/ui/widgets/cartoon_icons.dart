import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Renders a crisp 3D cartoon Phillips-head screw matching the reference art style.
class ScrewHeadWidget extends StatelessWidget {
  final ScrewColor color;
  final double size;

  const ScrewHeadWidget({
    super.key,
    required this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ScrewHeadPainter(color),
    );
  }
}

class _ScrewHeadPainter extends CustomPainter {
  final ScrewColor screwColor;
  _ScrewHeadPainter(this.screwColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    drawCartoonScrew(canvas, center, r, screwColor);
  }

  @override
  bool shouldRepaint(covariant _ScrewHeadPainter oldDelegate) =>
      oldDelegate.screwColor != screwColor;
}

/// Shared canvas drawing routine for cartoon Phillips screws (used on board, toolboxes, and flying VFX).
void drawCartoonScrew(
  Canvas canvas,
  Offset center,
  double radius,
  ScrewColor color, {
  double rotation = 0.0,
  double opacity = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);

  // Soft drop shadow
  canvas.drawCircle(
    Offset(0, radius * 0.14),
    radius,
    Paint()..color = Colors.black.withValues(alpha: 0.22 * opacity),
  );

  // Outer dark rim
  canvas.drawCircle(
    Offset.zero,
    radius,
    Paint()..color = color.darkRim.withValues(alpha: opacity),
  );

  // Main screw head body
  canvas.drawCircle(
    Offset(0, -radius * 0.04),
    radius * 0.88,
    Paint()..color = color.fill.withValues(alpha: opacity),
  );

  // Top-left glossy highlight arc
  canvas.drawArc(
    Rect.fromCircle(center: Offset(0, -radius * 0.05), radius: radius * 0.72),
    -math.pi * 0.85,
    math.pi * 0.65,
    false,
    Paint()
      ..color = color.lightHighlight.withValues(alpha: 0.85 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.18
      ..strokeCap = StrokeCap.round,
  );

  // Phillips cross (+) slot
  final crossPaint = Paint()
    ..color = color.slotColor.withValues(alpha: opacity)
    ..strokeWidth = radius * 0.28
    ..strokeCap = StrokeCap.round;

  final arm = radius * 0.44;
  canvas.drawLine(Offset(-arm, 0), Offset(arm, 0), crossPaint);
  canvas.drawLine(Offset(0, -arm), Offset(0, arm), crossPaint);

  canvas.restore();
}

/// Glossy Splash App Icon (Blue sunburst + Golden Yellow & Pink 3D Screws + Sparkles).
class OnScrewNutsLogo extends StatelessWidget {
  final double size;
  const OnScrewNutsLogo({super.key, this.size = 132});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: Colors.white, width: size * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.21),
        child: CustomPaint(
          size: Size.square(size),
          painter: _LogoPainter(),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.75;

    // Vivid sky-blue radial background
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF8BE9FF), Color(0xFF1BB7FF), Color(0xFF007CE0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Sunburst rays
    final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.20);
    const rayCount = 12;
    for (int i = 0; i < rayCount; i++) {
      final a1 = (i * 2 * math.pi) / rayCount;
      final a2 = a1 + math.pi / rayCount;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a1) * r, c.dy + math.sin(a1) * r)
        ..lineTo(c.dx + math.cos(a2) * r, c.dy + math.sin(a2) * r)
        ..close();
      canvas.drawPath(path, rayPaint);
    }

    // Draw Big Golden Yellow 3D Screw (left)
    _drawTilted3DScrew(
      canvas,
      Offset(size.width * 0.39, size.height * 0.45),
      size.width * 0.24,
      -0.38,
      const Color(0xFFFFD43B),
      const Color(0xFFE07A00),
      const Color(0xFF5A2B00),
    );

    // Draw Smaller Pink/Magenta 3D Screw (right)
    _drawTilted3DScrew(
      canvas,
      Offset(size.width * 0.67, size.height * 0.57),
      size.width * 0.17,
      0.52,
      const Color(0xFFFF66DF),
      const Color(0xFFB5179E),
      const Color(0xFF4A0745),
    );

    // Sparkles
    _drawSparkle(canvas, Offset(size.width * 0.80, size.height * 0.34), size.width * 0.08);
    _drawSparkle(canvas, Offset(size.width * 0.24, size.height * 0.70), size.width * 0.065);
    _drawSparkle(canvas, Offset(size.width * 0.74, size.height * 0.78), size.width * 0.05);
  }

  void _drawTilted3DScrew(
    Canvas canvas,
    Offset pos,
    double radius,
    double tilt,
    Color topColor,
    Color bodyColor,
    Color outline,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(tilt);

    // Threaded cone shaft
    final shaftPath = Path()
      ..moveTo(-radius * 0.45, radius * 0.35)
      ..lineTo(radius * 0.45, radius * 0.35)
      ..lineTo(0, radius * 1.65)
      ..close();

    canvas.drawPath(shaftPath, Paint()..color = bodyColor);
    canvas.drawPath(
      shaftPath,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round,
    );

    // Thread grooves
    final threadPaint = Paint()
      ..color = outline.withValues(alpha: 0.7)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-radius * 0.34, radius * 0.68), Offset(radius * 0.34, radius * 0.60), threadPaint);
    canvas.drawLine(Offset(-radius * 0.24, radius * 0.98), Offset(radius * 0.24, radius * 0.90), threadPaint);
    canvas.drawLine(Offset(-radius * 0.14, radius * 1.28), Offset(radius * 0.14, radius * 1.22), threadPaint);

    // 3D oval head
    final headRect = Rect.fromCenter(center: Offset.zero, width: radius * 2.0, height: radius * 1.45);
    canvas.drawOval(headRect.shift(Offset(0, radius * 0.18)), Paint()..color = bodyColor);
    canvas.drawOval(headRect, Paint()..color = topColor);
    canvas.drawOval(
      headRect,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Cross slot
    final crossPaint = Paint()
      ..color = bodyColor
      ..strokeWidth = radius * 0.26
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-radius * 0.44, -radius * 0.08), Offset(radius * 0.44, radius * 0.08), crossPaint);
    canvas.drawLine(Offset(-radius * 0.10, -radius * 0.32), Offset(radius * 0.10, radius * 0.32), crossPaint);

    canvas.restore();
  }

  void _drawSparkle(Canvas canvas, Offset center, double r) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cartoon Red Power Drill Icon (Booster 1)
class DrillBoosterIcon extends StatelessWidget {
  final double size;
  const DrillBoosterIcon({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _DrillIconPainter());
  }
}

class _DrillIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final outline = Paint()
      ..color = AppTheme.outlineDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.055
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Silver drill bit pointing left
    canvas.drawLine(
      Offset(s * 0.08, s * 0.38),
      Offset(s * 0.30, s * 0.38),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = s * 0.085
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(s * 0.08, s * 0.38),
      Offset(s * 0.28, s * 0.38),
      Paint()
        ..color = AppTheme.outlineDark
        ..strokeWidth = s * 0.03
        ..strokeCap = StrokeCap.round,
    );

    // Grey chuck
    final chuck = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.26, s * 0.27, s * 0.14, s * 0.22),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(chuck, Paint()..color = const Color(0xFFB0BEC5));
    canvas.drawRRect(chuck, outline);

    // Handle
    final handlePath = Path()
      ..moveTo(s * 0.58, s * 0.48)
      ..lineTo(s * 0.78, s * 0.48)
      ..lineTo(s * 0.84, s * 0.84)
      ..lineTo(s * 0.62, s * 0.84)
      ..close();
    canvas.drawPath(handlePath, Paint()..color = const Color(0xFFE53946));
    canvas.drawPath(handlePath, outline);

    // Main red drill body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.38, s * 0.20, s * 0.46, s * 0.34),
      Radius.circular(s * 0.12),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFF4D5A));
    canvas.drawRRect(body, outline);

    // Vent lines
    final vent = Paint()
      ..color = AppTheme.outlineDark
      ..strokeWidth = s * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.62, s * 0.30), Offset(s * 0.74, s * 0.30), vent);
    canvas.drawLine(Offset(s * 0.62, s * 0.39), Offset(s * 0.74, s * 0.39), vent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cartoon Hammer Icon (Booster 2)
class HammerBoosterIcon extends StatelessWidget {
  final double size;
  const HammerBoosterIcon({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _HammerIconPainter());
  }
}

class _HammerIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.translate(s * 0.5, s * 0.5);
    canvas.rotate(-0.68);
    canvas.translate(-s * 0.5, -s * 0.5);

    final outline = Paint()
      ..color = AppTheme.outlineDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.055
      ..strokeJoin = StrokeJoin.round;

    // Wooden/Orange handle
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.42, s * 0.34, s * 0.16, s * 0.54),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(handle, Paint()..color = const Color(0xFFF59E0B));
    // Dark grip on lower half
    final grip = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.42, s * 0.58, s * 0.16, s * 0.28),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(grip, Paint()..color = const Color(0xFF37474F));
    canvas.drawRRect(handle, outline);

    // Metallic silver hammer head
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.20, s * 0.16, s * 0.58, s * 0.22),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(head, Paint()..color = const Color(0xFFB0BEC5));
    // Gloss stripe
    canvas.drawLine(
      Offset(s * 0.28, s * 0.22),
      Offset(s * 0.68, s * 0.22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = s * 0.045
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(head, outline);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cartoon Broom / Brush Icon (Booster 3)
class BroomBoosterIcon extends StatelessWidget {
  final double size;
  const BroomBoosterIcon({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _BroomIconPainter());
  }
}

class _BroomIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.translate(s * 0.5, s * 0.5);
    canvas.rotate(0.62);
    canvas.translate(-s * 0.5, -s * 0.5);

    final outline = Paint()
      ..color = AppTheme.outlineDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.055
      ..strokeJoin = StrokeJoin.round;

    // Blue handle
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.43, s * 0.10, s * 0.14, s * 0.34),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(handle, Paint()..color = const Color(0xFF2196F3));
    canvas.drawRRect(handle, outline);

    // Blue cap
    final cap = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.28, s * 0.39, s * 0.44, s * 0.14),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(cap, Paint()..color = const Color(0xFF1976D2));
    canvas.drawRRect(cap, outline);

    // Yellow bristles fan
    final bristlePath = Path()
      ..moveTo(s * 0.30, s * 0.52)
      ..lineTo(s * 0.70, s * 0.52)
      ..lineTo(s * 0.80, s * 0.86)
      ..lineTo(s * 0.20, s * 0.86)
      ..close();
    canvas.drawPath(bristlePath, Paint()..color = const Color(0xFFFFCA28));
    // Orange bottom rim
    final bottomStrip = Path()
      ..moveTo(s * 0.23, s * 0.75)
      ..lineTo(s * 0.77, s * 0.75)
      ..lineTo(s * 0.80, s * 0.86)
      ..lineTo(s * 0.20, s * 0.86)
      ..close();
    canvas.drawPath(bottomStrip, Paint()..color = const Color(0xFFFF8F00));
    canvas.drawPath(bristlePath, outline);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gold Coin Icon used in Coin Pill, Booster Purchase, and Shop Packs.
class CoinIcon extends StatelessWidget {
  final double size;
  const CoinIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEE6B), Color(0xFFF5A623)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF9E5A00), width: size * 0.08),
      ),
      child: Center(
        child: Icon(
          Icons.star_rounded,
          color: const Color(0xFFCC7A00),
          size: size * 0.58,
        ),
      ),
    );
  }
}

/// Outlined Bold Game Text matching "LEVEL 2", "SHOP", "FREE", "₹100.00" style.
class OutlinedGameText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;

  const OutlinedGameText(
    this.text, {
    super.key,
    this.fontSize = 22,
    this.fillColor = Colors.white,
    this.strokeColor = AppTheme.outlineDark,
    this.strokeWidth = 3.5,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            color: fillColor,
          ),
        ),
      ],
    );
  }
}
