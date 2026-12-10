import 'dart:async';
import 'package:flutter/material.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/cartoon_icons.dart';
import 'main_menu_screen.dart';

/// Matches Reference Screenshot 1: Soft cream background, glossy screw app icon, animated LOADING text.
class SplashScreen extends StatefulWidget {
  final GameStore store;
  final Duration splashDuration;

  const SplashScreen({
    super.key,
    required this.store,
    this.splashDuration = const Duration(milliseconds: 1400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  Timer? _dotTimer;
  Timer? _navTimer;
  int _dots = 1;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _dotTimer = Timer.periodic(const Duration(milliseconds: 350), (_) {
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
        PageRouteBuilder(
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
    _dotTimer?.cancel();
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.boardCreamBg,
      body: SafeArea(
        child: SizedBox.expand(
          child: Column(
            children: [
              const Spacer(flex: 5),
              ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                  CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
                ),
                child: const OnScrewNutsLogo(size: 138),
              ),
              const Spacer(flex: 3),
              Text(
                'LOADING${'.' * _dots}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  color: Color(0xFF3E352F),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
