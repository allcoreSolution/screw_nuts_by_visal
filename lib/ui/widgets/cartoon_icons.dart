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

  // Soft ground shadow + 3D extruded metal skirt
  canvas.drawCircle(
    Offset(0, radius * 0.22),
    radius,
    Paint()..color = Colors.black.withValues(alpha: 0.24 * opacity),
  );
  canvas.drawCircle(
    Offset(0, radius * 0.11),
    radius,
    Paint()..color = color.darkRim.withValues(alpha: opacity),
  );

  // Outer chamfered rim
  canvas.drawCircle(
    Offset.zero,
    radius,
    Paint()..color = color.darkRim.withValues(alpha: opacity),
  );

  // 3D Spherical dome head with radial specular shading
  final domeCenter = Offset(0, -radius * 0.04);
  canvas.drawCircle(
    domeCenter,
    radius * 0.88,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.34, -0.38),
        radius: 0.96,
        colors: [
          Color.lerp(color.fill, Colors.white, 0.36)!.withValues(alpha: opacity),
          color.fill.withValues(alpha: opacity),
          Color.lerp(color.fill, color.darkRim, 0.38)!.withValues(alpha: opacity),
        ],
        stops: const [0.0, 0.56, 1.0],
      ).createShader(Rect.fromCircle(center: domeCenter, radius: radius * 0.88)),
  );

  // Top-left glossy highlight arc
  canvas.drawArc(
    Rect.fromCircle(center: Offset(0, -radius * 0.05), radius: radius * 0.72),
    -math.pi * 0.86,
    math.pi * 0.68,
    false,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.62 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.16
      ..strokeCap = StrokeCap.round,
  );

  // Recessed Phillips cross (+) slot with crisp lower-edge specular rim
  final arm = radius * 0.44;
  final rimHighlight = Paint()
    ..color = Colors.white.withValues(alpha: 0.34 * opacity)
    ..strokeWidth = radius * 0.24
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(-arm, radius * 0.07), Offset(arm, radius * 0.07), rimHighlight);
  canvas.drawLine(Offset(radius * 0.06, -arm), Offset(radius * 0.06, arm), rimHighlight);

  final crossPaint = Paint()
    ..color = color.slotColor.withValues(alpha: opacity)
    ..strokeWidth = radius * 0.27
    ..strokeCap = StrokeCap.round;

  canvas.drawLine(Offset(-arm, 0), Offset(arm, 0), crossPaint);
  canvas.drawLine(Offset(0, -arm), Offset(0, arm), crossPaint);

  canvas.restore();
}

/// Official Glossy Golden-Framed App Logo (`assets/images/app_logo.png`)
/// with crisp transparent rounded corners and warm drop shadow across Splash, Home,
/// Settings, and Pause UI.
class OnScrewNutsLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const OnScrewNutsLogo({
    super.key,
    this.size = 132,
    this.showShadow = true,
  });

  static const String assetPath = 'assets/images/app_logo.png';

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.19);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0xFF5A2E06).withValues(alpha: 0.30),
                  blurRadius: (size * 0.14).clamp(6.0, 22.0),
                  offset: Offset(0, (size * 0.065).clamp(3.0, 10.0)),
                ),
                BoxShadow(
                  color: const Color(0xFFFFCA28).withValues(alpha: 0.32),
                  blurRadius: (size * 0.12).clamp(4.0, 18.0),
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, _, _) => CustomPaint(
            size: Size.square(size),
            painter: _LogoPainter(),
          ),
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

/// Chunky 3D Gold Coin Icon used in Coin Pill, Booster Purchase, and Shop Packs.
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
        gradient: const RadialGradient(
          center: Alignment(-0.32, -0.36),
          radius: 0.95,
          colors: [Color(0xFFFFF799), Color(0xFFFFCA28), Color(0xFFD97706)],
          stops: [0.0, 0.58, 1.0],
        ),
        border: Border.all(color: const Color(0xFF8C4A00), width: size * 0.085),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9E5400),
            offset: Offset(0, size * 0.10),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: Offset(0, size * 0.14),
            blurRadius: 2.5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.08,
            left: size * 0.16,
            right: size * 0.16,
            height: size * 0.24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Icon(
            Icons.star_rounded,
            color: const Color(0xFFAC5F00),
            size: size * 0.56,
          ),
        ],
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
