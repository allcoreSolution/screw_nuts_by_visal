import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Shared branding constant displayed across OnScrewNuts screens, dialogs, and metadata.
const String kDeveloperCreditText = 'Developed by Vishal Chauhan';

/// Visual style variants for [DeveloperCreditBadge].
enum DeveloperCreditVariant {
  /// Glowing translucent gold-accent pill for dark / royal-blue surfaces (e.g. Splash Screen).
  onDark,

  /// Tactile 3D cream/gold pill for bright game screens (Home, Levels, Shop, Themes, Settings).
  pill,

  /// Ultra-compact inline text for dialogs and tight footers.
  subtle,
}

/// Reusable branding badge rendering "Developed by Vishal Chauhan" consistently
/// across all screens and popups without causing layout overflow.
class DeveloperCreditBadge extends StatelessWidget {
  final DeveloperCreditVariant variant;
  final EdgeInsetsGeometry padding;

  const DeveloperCreditBadge({
    super.key,
    this.variant = DeveloperCreditVariant.pill,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final Widget content;
    switch (variant) {
      case DeveloperCreditVariant.onDark:
        content = Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFFFFD84D).withValues(alpha: 0.55),
              width: 1.3,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_rounded,
                size: 14,
                color: Color(0xFFFFD84D),
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  kDeveloperCreditText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.35,
                    shadows: [
                      Shadow(
                        color: Color(0x88001A52),
                        offset: Offset(0, 1.2),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
        break;

      case DeveloperCreditVariant.pill:
        content = Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFFDF7), Color(0xFFF6EBD5)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppTheme.outlineDark.withValues(alpha: 0.32),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.outlineDark.withValues(alpha: 0.16),
                offset: const Offset(0, 2.2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 13,
                color: Color(0xFFD9820B),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  kDeveloperCreditText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.outlineDark.withValues(alpha: 0.88),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.25,
                  ),
                ),
              ),
            ],
          ),
        );
        break;

      case DeveloperCreditVariant.subtle:
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.code_rounded,
              size: 12,
              color: AppTheme.outlineDark.withValues(alpha: 0.56),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                kDeveloperCreditText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.outlineDark.withValues(alpha: 0.68),
                  fontSize: 10.8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        );
        break;
    }

    return Padding(
      padding: padding,
      child: Center(child: content),
    );
  }
}
