import 'package:flutter/material.dart';

/// One complete visual theme. Every themed colour in the app comes from the
/// active [ThemePack] (see [AppTheme] getters), so switching a theme re-colours
/// the whole app live.
class ThemePack {
  final String id;
  final String name;
  final String tagline;

  final Color seed;
  final Color bg;
  final Color bgDark;
  final Color holeEmpty;
  final Color holeShadow;
  final Color greenTop;
  final Color greenBottom;
  final Color blueTop;
  final Color blueBottom;
  final Color yellowTop;
  final Color yellowBottom;
  final Color yellowBorder;

  /// 0 = not level-gated. Otherwise unlocks automatically at this level.
  final int unlockLevel;

  /// 0 = cannot be bought with coins.
  final int unlockCoins;

  const ThemePack({
    required this.id,
    required this.name,
    required this.tagline,
    required this.seed,
    required this.bg,
    required this.bgDark,
    required this.holeEmpty,
    required this.holeShadow,
    required this.greenTop,
    required this.greenBottom,
    required this.blueTop,
    required this.blueBottom,
    required this.yellowTop,
    required this.yellowBottom,
    required this.yellowBorder,
    this.unlockLevel = 0,
    this.unlockCoins = 0,
  });

  bool get isFree => unlockLevel == 0 && unlockCoins == 0;
}

/// Holds the 8 built-in themes and the currently active one.
class ThemeRegistry {
  ThemeRegistry._();

  static const ThemePack classic = ThemePack(
    id: 'classic',
    name: 'Classic Cream',
    tagline: 'The original warm cartoon look',
    seed: Color(0xFF3B82F6),
    bg: Color(0xFFF0E6CD),
    bgDark: Color(0xFFE5D7B6),
    holeEmpty: Color(0xFFA7ACB5),
    holeShadow: Color(0xFF7D838E),
    greenTop: Color(0xFF56D431),
    greenBottom: Color(0xFF34A818),
    blueTop: Color(0xFF3FA4FF),
    blueBottom: Color(0xFF1976E8),
    yellowTop: Color(0xFFFFE55C),
    yellowBottom: Color(0xFFF5C12E),
    yellowBorder: Color(0xFFB38618),
  );

  static const ThemePack night = ThemePack(
    id: 'night',
    name: 'Night Mode',
    tagline: 'Dark and easy on the eyes',
    seed: Color(0xFF5B8DEF),
    bg: Color(0xFF3A4560),
    bgDark: Color(0xFF283147),
    holeEmpty: Color(0xFF6B7690),
    holeShadow: Color(0xFF454F66),
    greenTop: Color(0xFF4ADE80),
    greenBottom: Color(0xFF22A055),
    blueTop: Color(0xFF5AA9FF),
    blueBottom: Color(0xFF2F6FDB),
    yellowTop: Color(0xFFFFD84D),
    yellowBottom: Color(0xFFE8A91C),
    yellowBorder: Color(0xFF9A6F0E),
  );

  static const ThemePack ocean = ThemePack(
    id: 'ocean',
    name: 'Ocean Breeze',
    tagline: 'Aqua waves and sea foam',
    seed: Color(0xFF1AA7C8),
    bg: Color(0xFFD6F1F7),
    bgDark: Color(0xFFA9E0EC),
    holeEmpty: Color(0xFF9DB7C4),
    holeShadow: Color(0xFF6F8D9C),
    greenTop: Color(0xFF2ED3B7),
    greenBottom: Color(0xFF17A58C),
    blueTop: Color(0xFF38B6FF),
    blueBottom: Color(0xFF1A86D6),
    yellowTop: Color(0xFFFFE08A),
    yellowBottom: Color(0xFFF2B84B),
    yellowBorder: Color(0xFFB58421),
    unlockLevel: 10,
  );

  static const ThemePack candy = ThemePack(
    id: 'candy',
    name: 'Candy Pop',
    tagline: 'Sweet, glossy and pink',
    seed: Color(0xFFE0489A),
    bg: Color(0xFFFFE3F1),
    bgDark: Color(0xFFFFC6E2),
    holeEmpty: Color(0xFFC9A9BC),
    holeShadow: Color(0xFFA07C92),
    greenTop: Color(0xFF6EE7B7),
    greenBottom: Color(0xFF34C28F),
    blueTop: Color(0xFFFF7BC0),
    blueBottom: Color(0xFFE0489A),
    yellowTop: Color(0xFFFFE97A),
    yellowBottom: Color(0xFFFFC933),
    yellowBorder: Color(0xFFC79417),
    unlockCoins: 500,
  );

  static const ThemePack forest = ThemePack(
    id: 'forest',
    name: 'Forest Camp',
    tagline: 'Leaves, wood and fresh air',
    seed: Color(0xFF4C8C3A),
    bg: Color(0xFFDDE8C8),
    bgDark: Color(0xFFC3D4A5),
    holeEmpty: Color(0xFFA3A894),
    holeShadow: Color(0xFF7B806C),
    greenTop: Color(0xFF6BCB3C),
    greenBottom: Color(0xFF3F9A1F),
    blueTop: Color(0xFFC58B4E),
    blueBottom: Color(0xFF9A6431),
    yellowTop: Color(0xFFF7D45A),
    yellowBottom: Color(0xFFE3A92B),
    yellowBorder: Color(0xFFA87A14),
    unlockCoins: 500,
  );

  static const ThemePack sunset = ThemePack(
    id: 'sunset',
    name: 'Sunset Glow',
    tagline: 'Warm orange and purple sky',
    seed: Color(0xFFE0662B),
    bg: Color(0xFFFFE2C9),
    bgDark: Color(0xFFFFC49B),
    holeEmpty: Color(0xFFBBA79B),
    holeShadow: Color(0xFF90796C),
    greenTop: Color(0xFFF6A31B),
    greenBottom: Color(0xFFE07B0B),
    blueTop: Color(0xFFB061E8),
    blueBottom: Color(0xFF7B3CC4),
    yellowTop: Color(0xFFFFD866),
    yellowBottom: Color(0xFFFFB629),
    yellowBorder: Color(0xFFC78510),
    unlockLevel: 30,
  );

  static const ThemePack space = ThemePack(
    id: 'space',
    name: 'Space Neon',
    tagline: 'Neon glow among the stars',
    seed: Color(0xFF7C3AED),
    bg: Color(0xFF3B3670),
    bgDark: Color(0xFF26214D),
    holeEmpty: Color(0xFF6C68A8),
    holeShadow: Color(0xFF45417C),
    greenTop: Color(0xFF2CF2C4),
    greenBottom: Color(0xFF12B894),
    blueTop: Color(0xFFB26BFF),
    blueBottom: Color(0xFF7C3AED),
    yellowTop: Color(0xFFFFE14D),
    yellowBottom: Color(0xFFFFB700),
    yellowBorder: Color(0xFFB98200),
    unlockCoins: 800,
  );

  static const ThemePack workshop = ThemePack(
    id: 'workshop',
    name: 'Workshop Metal',
    tagline: 'Steel, rivets and warning tape',
    seed: Color(0xFF4B5563),
    bg: Color(0xFFD9DCE1),
    bgDark: Color(0xFFB7BCC5),
    holeEmpty: Color(0xFF9AA0AA),
    holeShadow: Color(0xFF6D737E),
    greenTop: Color(0xFF5FC94B),
    greenBottom: Color(0xFF3A9A2B),
    blueTop: Color(0xFF5B8FC9),
    blueBottom: Color(0xFF3B6AA0),
    yellowTop: Color(0xFFFFD21F),
    yellowBottom: Color(0xFFF2A900),
    yellowBorder: Color(0xFFA87700),
    unlockLevel: 50,
  );

  static const ThemePack royalPalace = ThemePack(
    id: 'royal_palace',
    name: 'Royal Palace',
    tagline: 'Festive magenta arches and golden glow',
    seed: Color(0xFFA62C96),
    bg: Color(0xFFB52E9E),
    bgDark: Color(0xFF7D1D72),
    holeEmpty: Color(0xFF9C84A8),
    holeShadow: Color(0xFF5D3A6E),
    greenTop: Color(0xFF66DC3B),
    greenBottom: Color(0xFF39A81E),
    blueTop: Color(0xFF4CA8FF),
    blueBottom: Color(0xFF2272DC),
    yellowTop: Color(0xFFFFE566),
    yellowBottom: Color(0xFFF5B81E),
    yellowBorder: Color(0xFFA87008),
    unlockLevel: 20,
  );

  static const ThemePack festiveWood = ThemePack(
    id: 'festive_wood',
    name: 'Festive Wood',
    tagline: 'Warm timber planks & diya marigold glow',
    seed: Color(0xFFD97706),
    bg: Color(0xFFE7D3B3),
    bgDark: Color(0xFFCCAC80),
    holeEmpty: Color(0xFF8C7258),
    holeShadow: Color(0xFF5D4632),
    greenTop: Color(0xFF22C55E),
    greenBottom: Color(0xFF15803D),
    blueTop: Color(0xFF38BDF8),
    blueBottom: Color(0xFF0284C7),
    yellowTop: Color(0xFFFDE047),
    yellowBottom: Color(0xFFEA580C),
    yellowBorder: Color(0xFF9A3412),
    unlockLevel: 55,
  );

  static const ThemePack steelTimber = ThemePack(
    id: 'steel_timber',
    name: 'Steel & Timber',
    tagline: 'Aqua sky canvas for steel & carved wood',
    seed: Color(0xFF3B9CB8),
    bg: Color(0xFF72C5DA),
    bgDark: Color(0xFF3E9AB6),
    holeEmpty: Color(0xFF364152),
    holeShadow: Color(0xFF1F2937),
    greenTop: Color(0xFF56D431),
    greenBottom: Color(0xFF34A818),
    blueTop: Color(0xFF38BDF8),
    blueBottom: Color(0xFF0284C7),
    yellowTop: Color(0xFFFBBF24),
    yellowBottom: Color(0xFFD97706),
    yellowBorder: Color(0xFF92400E),
    unlockLevel: 65,
  );

  static const ThemePack royalMaster = ThemePack(
    id: 'royal_master',
    name: 'Royal Master',
    tagline: 'Imperial violet and gilded gold',
    seed: Color(0xFF9333EA),
    bg: Color(0xFFECE2FA),
    bgDark: Color(0xFFD8C2F5),
    holeEmpty: Color(0xFFA695BF),
    holeShadow: Color(0xFF756094),
    greenTop: Color(0xFFA855F7),
    greenBottom: Color(0xFF7E22CE),
    blueTop: Color(0xFF60A5FA),
    blueBottom: Color(0xFF2563EB),
    yellowTop: Color(0xFFFFE066),
    yellowBottom: Color(0xFFEAB308),
    yellowBorder: Color(0xFFA16207),
    unlockLevel: 75,
  );

  static const ThemePack obsidianLegend = ThemePack(
    id: 'obsidian_legend',
    name: 'Obsidian Legend',
    tagline: 'Midnight crimson and molten gold',
    seed: Color(0xFFE11D48),
    bg: Color(0xFF2B2233),
    bgDark: Color(0xFF1A1421),
    holeEmpty: Color(0xFF5B4C69),
    holeShadow: Color(0xFF362A42),
    greenTop: Color(0xFFF43F5E),
    greenBottom: Color(0xFFBE123C),
    blueTop: Color(0xFFC084FC),
    blueBottom: Color(0xFF7E22CE),
    yellowTop: Color(0xFFFFDF5D),
    yellowBottom: Color(0xFFF59E0B),
    yellowBorder: Color(0xFFB45309),
    unlockLevel: 95,
  );

  static const List<ThemePack> all = [
    classic,
    night,
    ocean,
    candy,
    forest,
    sunset,
    space,
    workshop,
    royalPalace,
    festiveWood,
    steelTimber,
    royalMaster,
    obsidianLegend,
  ];

  /// Rebuilds the MaterialApp when the theme changes.
  static final ValueNotifier<ThemePack> notifier =
      ValueNotifier<ThemePack>(classic);

  static ThemePack get active => notifier.value;

  static void setActive(ThemePack pack) => notifier.value = pack;

  static ThemePack byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return classic;
  }
}
