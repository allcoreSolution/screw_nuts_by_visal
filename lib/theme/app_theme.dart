import 'package:flutter/material.dart';
import 'theme_pack.dart';

/// Visual palette and styling constants matching the OnScrewNuts cartoon-glossy art style.
class AppTheme {
  AppTheme._();

  static Color get boardCreamBg => ThemeRegistry.active.bg;
  static Color get boardCreamDark => ThemeRegistry.active.bgDark;
  static const Color outlineDark = Color(0xFF3E352F);
  static Color get holeEmpty => ThemeRegistry.active.holeEmpty;
  static Color get holeInnerShadow => ThemeRegistry.active.holeShadow;
  static Color get boosterYellowTop => ThemeRegistry.active.yellowTop;
  static Color get boosterYellowBottom => ThemeRegistry.active.yellowBottom;
  static Color get boosterYellowBorder => ThemeRegistry.active.yellowBorder;
  static Color get greenButtonTop => ThemeRegistry.active.greenTop;
  static Color get greenButtonBottom => ThemeRegistry.active.greenBottom;
  static Color get blueButtonTop => ThemeRegistry.active.blueTop;
  static Color get blueButtonBottom => ThemeRegistry.active.blueBottom;
  static const Color shopAwningRed = Color(0xFFE4574D);
  static const Color shopAwningCream = Color(0xFFF7EBD5);
  static const Color ribbonRed = Color(0xFFE53935);
  static const Color coinGold = Color(0xFFFFD53D);
  static const Color coinOrange = Color(0xFFF59E0B);

  static ThemeData buildTheme() {
    final pack = ThemeRegistry.active;
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pack.bg,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: pack.seed,
        surface: pack.bg,
      ),
    );
  }
}

/// Distinct screw & toolbox color themes with cartoon highlight, cross slot, and outline colors.
enum ScrewColor {
  blue,
  purple,
  green,
  orange,
  brown,
  red,
  pink,
  cyan,
}

extension ScrewColorStyle on ScrewColor {
  String get label {
    switch (this) {
      case ScrewColor.blue:
        return 'Blue';
      case ScrewColor.purple:
        return 'Purple';
      case ScrewColor.green:
        return 'Green';
      case ScrewColor.orange:
        return 'Orange';
      case ScrewColor.brown:
        return 'Brown';
      case ScrewColor.red:
        return 'Red';
      case ScrewColor.pink:
        return 'Pink';
      case ScrewColor.cyan:
        return 'Cyan';
    }
  }

  Color get fill {
    switch (this) {
      case ScrewColor.blue:
        return const Color(0xFF5B6DF6);
      case ScrewColor.purple:
        return const Color(0xFFB043E8);
      case ScrewColor.green:
        return const Color(0xFF3EC44C);
      case ScrewColor.orange:
        return const Color(0xFFF2852E);
      case ScrewColor.brown:
        return const Color(0xFF8C624A);
      case ScrewColor.red:
        return const Color(0xFFEB3B5A);
      case ScrewColor.pink:
        return const Color(0xFFFF5EC4);
      case ScrewColor.cyan:
        return const Color(0xFF2BC4E0);
    }
  }

  Color get darkRim {
    switch (this) {
      case ScrewColor.blue:
        return const Color(0xFF313F9F);
      case ScrewColor.purple:
        return const Color(0xFF6B1A99);
      case ScrewColor.green:
        return const Color(0xFF1F7A2A);
      case ScrewColor.orange:
        return const Color(0xFFA64D0B);
      case ScrewColor.brown:
        return const Color(0xFF543728);
      case ScrewColor.red:
        return const Color(0xFF9C1630);
      case ScrewColor.pink:
        return const Color(0xFFA82479);
      case ScrewColor.cyan:
        return const Color(0xFF14768A);
    }
  }

  Color get lightHighlight {
    switch (this) {
      case ScrewColor.blue:
        return const Color(0xFF94A1FF);
      case ScrewColor.purple:
        return const Color(0xFFD88BFF);
      case ScrewColor.green:
        return const Color(0xFF86ED90);
      case ScrewColor.orange:
        return const Color(0xFFFFB570);
      case ScrewColor.brown:
        return const Color(0xFFB58A72);
      case ScrewColor.red:
        return const Color(0xFFFF7A91);
      case ScrewColor.pink:
        return const Color(0xFFFFA3DC);
      case ScrewColor.cyan:
        return const Color(0xFF86E8FA);
    }
  }

  Color get slotColor => darkRim;
}

/// Translucent pastel colors for overlapping glass/acrylic plates.
class PlatePalette {
  PlatePalette._();

  static const Color greyBase = Color(0xCC9FA4AA);
  static const Color skyBlue = Color(0xCC68C3F2);
  static const Color mintGreen = Color(0xCC5CD68D);
  static const Color softPink = Color(0xCCDF70C2);
  static const Color warmYellow = Color(0xCCE6CA5A);
  static const Color lavender = Color(0xCC9B7CF6);
  static const Color coral = Color(0xCCF27B7B);
  static const Color teal = Color(0xCC4AD1C8);

  // Artistic Intermediate & Advanced design palettes (Wood, Lotus, Royal Gold, Frosted Glass)
  static const Color woodLight = Color(0xFFE8B878);
  static const Color woodOak = Color(0xFFD2934E);
  static const Color woodWalnut = Color(0xFFA46331);
  static const Color royalGold = Color(0xFFF6C33E);
  static const Color royalCobalt = Color(0xDD2E72E8);
  static const Color lotusPink = Color(0xDDF493DA);
  static const Color lotusViolet = Color(0xDDC68CFA);
  static const Color frostedWhite = Color(0xB8E4ECF7);

  // Master Tier: Brushed Steel Armor on Carved Orange-Wood Silhouette palette
  static const Color woodTerracotta = Color(0xFFD96B1F);
  static const Color steelLight = Color(0xFFDCE4EE);
  static const Color steelMid = Color(0xFFB7C6D6);
  static const Color steelDark = Color(0xFF93A5B8);
}
