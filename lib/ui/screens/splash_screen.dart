import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../state/game_store.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import 'main_menu_screen.dart';

/// Branded Warm-Wood Splash Screen showcasing the official golden-framed
/// [OnScrewNutsLogo] on a warm cream sunburst backdrop with live animated
/// diagonal-striped golden loading bar and developer credit badge.
class SplashScreen extends StatefulWidget {
  final GameStore store;
  final Duration splashDuration;

  const SplashScreen({
    super.key,
    required this.store,
    this.splashDuration = const Duration(milliseconds: 1450),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _loadBarCtrl;
  Timer? _dotTimer;
  Timer? _navTimer;
  int _dots = 3;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);

    _loadBarCtrl = AnimationController(
      vsync: this,
      duration: widget.splashDuration,
    )..forward();

    _dotTimer = Timer.periodic(const Duration(milliseconds: 320), (_) {
      if (!mounted) return;
      setState(() => _dots = (_dots % 3) + 1);
    });

    _boot();
  }

  Future<void> _boot() async {
    if (!widget.store.isInitialized) {
      await widget.store.init();
    }
    _navTimer = Timer(widget.splashDuration, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, _, _) => MainMenuScreen(store: widget.store),
          transitionsBuilder: (_, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _loadBarCtrl.dispose();
    _dotTimer?.cancel();
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8E5C4),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Warm Cream Golden Sunburst Backdrop matching the golden app logo
          const RepaintBoundary(
            child: CustomPaint(
              painter: _WarmSunburstSplashPainter(),
              child: SizedBox.expand(),
            ),
          ),

          // 2. Hero Golden-Framed OnScrewNutsLogo + Live Animated Golden Loading Bar + Credit
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 4),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Soft warm golden radial halo behind logo
                    Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFD84D).withValues(alpha: 0.45),
                            const Color(0xFFFFB300).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.96, end: 1.035).animate(
                        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
                      ),
                      child: const OnScrewNutsLogo(
                        key: Key('splash_app_logo'),
                        size: 226,
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 3),
                Text(
                  'Loading${'.' * _dots}',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: Color(0xFF5A2508),
                    shadows: [
                      Shadow(
                        color: Color(0xAAFFF5DC),
                        offset: Offset(0, 1.4),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 54),
                  child: AnimatedBuilder(
                    animation: _loadBarCtrl,
                    builder: (_, _) {
                      final p = Curves.easeOutCubic.transform(_loadBarCtrl.value);
                      return SizedBox(
                        key: const Key('splash_loading_bar'),
                        width: double.infinity,
                        height: 22,
                        child: CustomPaint(
                          painter: _GoldenStripedLoadingBarPainter(
                            progress: p.clamp(0.08, 1.0),
                            stripePhase: _loadBarCtrl.value,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Spacer(flex: 2),
                const DeveloperCreditBadge(
                  key: Key('splash_developer_credit'),
                  variant: DeveloperCreditVariant.pill,
                  padding: EdgeInsets.only(bottom: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WarmSunburstSplashPainter extends CustomPainter {
  const _WarmSunburstSplashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Warm creamy golden radial gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.15),
          radius: 1.05,
          colors: [
            Color(0xFFFFF8E8),
            Color(0xFFF9E5C2),
            Color(0xFFF1CFA0),
          ],
          stops: [0.0, 0.56, 1.0],
        ).createShader(rect),
    );

    // Subtle warm sunlit rays radiating from behind the logo
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height);
    const rays = 14;
    final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.24);
    for (int i = 0; i < rays; i++) {
      final a0 = (i / rays) * math.pi * 2;
      final a1 = a0 + (math.pi / rays) * 0.72;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + math.cos(a0) * maxR, center.dy + math.sin(a0) * maxR)
        ..lineTo(center.dx + math.cos(a1) * maxR, center.dy + math.sin(a1) * maxR)
        ..close();
      canvas.drawPath(path, rayPaint);
    }

    // Subtle decorative golden star sparkles around corners
    const stars = [
      (Offset(0.14, 0.16), 7.5),
      (Offset(0.86, 0.18), 8.5),
      (Offset(0.12, 0.64), 6.5),
      (Offset(0.88, 0.60), 7.5),
      (Offset(0.20, 0.84), 6.0),
      (Offset(0.82, 0.82), 6.5),
    ];
    for (final s in stars) {
      _drawSparkle(
        canvas,
        Offset(size.width * s.$1.dx, size.height * s.$1.dy),
        s.$2,
        const Color(0xFFFFC125).withValues(alpha: 0.55),
      );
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renders the warm-cream rounded track with dark-brown cartoon outline and an animated
/// glossy golden diagonal-striped progress pill matching the OnScrewNuts splash artwork.
class _GoldenStripedLoadingBarPainter extends CustomPainter {
  final double progress;
  final double stripePhase;

  const _GoldenStripedLoadingBarPainter({
    required this.progress,
    required this.stripePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);
    final outerRRect = RRect.fromRectAndRadius(outerRect, radius);

    canvas.drawRRect(
      outerRRect.shift(const Offset(0, 2.2)),
      Paint()..color = const Color(0xFF5A2508).withValues(alpha: 0.20),
    );

    canvas.drawRRect(
      outerRRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE2C9A2), Color(0xFFF4E4C8), Color(0xFFFBF1DF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(outerRect),
    );

    final inset = 2.6;
    final innerH = size.height - inset * 2;
    final fillW = ((size.width - inset * 2) * progress).clamp(innerH, size.width - inset * 2);
    final fillRect = Rect.fromLTWH(inset, inset, fillW, innerH);
    final fillRRect = RRect.fromRectAndRadius(fillRect, Radius.circular(innerH / 2));

    canvas.save();
    canvas.clipRRect(fillRRect);

    canvas.drawRect(
      fillRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFEE66), Color(0xFFFFC11E), Color(0xFFEB8A00)],
          stops: [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(fillRect),
    );

    final stripePaint = Paint()..color = const Color(0xFFF08B00).withValues(alpha: 0.34);
    const stripeW = 14.0;
    const step = 28.0;
    final shift = (stripePhase * step * 3.0) % step;
    for (double x = -step * 2 + shift; x < fillRect.right + step; x += step) {
      final stripe = Path()
        ..moveTo(x, fillRect.bottom)
        ..lineTo(x + stripeW, fillRect.bottom)
        ..lineTo(x + stripeW + innerH * 0.75, fillRect.top)
        ..lineTo(x + innerH * 0.75, fillRect.top)
        ..close();
      canvas.drawPath(stripe, stripePaint);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(fillRect.left + 4, fillRect.top + 1.5, fillRect.width - 8, innerH * 0.34),
        Radius.circular(innerH * 0.2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    canvas.restore();

    canvas.drawRRect(
      fillRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB35E00),
    );

    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFF5A2508),
    );
  }

  @override
  bool shouldRepaint(covariant _GoldenStripedLoadingBarPainter old) =>
      old.progress != progress || old.stripePhase != stripePhase;
}
