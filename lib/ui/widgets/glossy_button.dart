import 'package:flutter/material.dart';
import '../../services/sound_service.dart';
import '../../theme/app_theme.dart';
import 'cartoon_icons.dart';

/// Chunky 3D extruded arcade button with real bottom bevel wall, glossy top
/// specular reflection, physical press-down depth animation, and theme colours.
class GlossyButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? top;
  final Color? bottom;
  final double height;
  final double fontSize;
  final bool enabled;
  final bool showBadge;

  const GlossyButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.top,
    this.bottom,
    this.height = 56,
    this.fontSize = 18,
    this.enabled = true,
    this.showBadge = false,
  });

  @override
  State<GlossyButton> createState() => _GlossyButtonState();
}

class _GlossyButtonState extends State<GlossyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.enabled && widget.onTap != null;
    final top = on ? (widget.top ?? AppTheme.greenButtonTop) : const Color(0xFFC9CDD3);
    final bottom = on ? (widget.bottom ?? AppTheme.greenButtonBottom) : const Color(0xFF9EA3AB);
    final wallColor = Color.lerp(bottom, AppTheme.outlineDark, 0.45)!;
    final depth = _down ? 2.0 : 6.0;
    final pressOffsetY = _down ? 4.0 : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => setState(() => _down = true) : null,
      onTapUp: on ? (_) => setState(() => _down = false) : null,
      onTapCancel: on ? () => setState(() => _down = false) : null,
      onTap: on
          ? () {
              SoundService.instance.playButtonTap();
              widget.onTap!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 85),
        curve: Curves.easeOut,
        height: widget.height + 6.0,
        padding: EdgeInsets.only(top: pressOffsetY),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            // 3D Extruded Bottom Wall + Ground Shadow
            Positioned(
              left: 0,
              right: 0,
              top: depth,
              height: widget.height,
              child: Container(
                decoration: BoxDecoration(
                  color: wallColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.outlineDark, width: 2.8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: _down ? 0.18 : 0.28),
                      blurRadius: _down ? 4 : 10,
                      offset: Offset(0, _down ? 2 : 5),
                    ),
                  ],
                ),
              ),
            ),
            // Raised 3D Front Button Face
            SizedBox(
              height: widget.height,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(top, Colors.white, 0.14)!,
                      top,
                      bottom,
                    ],
                    stops: const [0.0, 0.48, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.outlineDark, width: 2.8),
                ),
                child: Stack(
                  children: [
                    // Glossy 3D top specular pill highlight
                    Positioned(
                      left: 6,
                      right: 6,
                      top: 3,
                      height: (widget.height * 0.28).clamp(8.0, 18.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.44),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: Colors.white, size: widget.fontSize + 6),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: OutlinedGameText(
                                widget.label,
                                fontSize: widget.fontSize,
                                strokeWidth: 3.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showBadge)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B7A), Color(0xFFD92638)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: const Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tactile 3D ceramic round icon button (back, settings, gift...) with extruded base & shine.
class RoundIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;
  final String? tooltip;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.showBadge = false,
    this.tooltip,
  });

  @override
  State<RoundIconButton> createState() => _RoundIconButtonState();
}

class _RoundIconButtonState extends State<RoundIconButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        SoundService.instance.playButtonTap();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: 46,
        height: 50,
        padding: EdgeInsets.only(top: _down ? 3 : 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 3D bottom extruded ceramic base
            Positioned(
              left: 0,
              right: 0,
              top: _down ? 1.5 : 4.0,
              height: 46,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBAC4D0),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.outlineDark, width: 2.4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
            // Raised glossy white face
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0xFFE9EEF5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.outlineDark, width: 2.4),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 3,
                    left: 9,
                    right: 9,
                    height: 11,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(widget.icon, color: AppTheme.outlineDark, size: 25),
                  ),
                ],
              ),
            ),
            if (widget.showBadge)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.ribbonRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return widget.tooltip == null ? button : Tooltip(message: widget.tooltip!, child: button);
  }
}

/// 3D raised coin counter pill with glossy top highlight & extruded bottom depth.
class CoinChip extends StatelessWidget {
  final int coins;
  const CoinChip({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 5, 14, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFEAEFF6)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.outlineDark, width: 2.4),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFF9AA4B2),
            offset: Offset(0, 3.5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            offset: const Offset(0, 5),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 26),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppTheme.outlineDark,
            ),
          ),
        ],
      ),
    );
  }
}
