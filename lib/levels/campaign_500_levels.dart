import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'advanced_levels.dart';
import 'expert_levels.dart';
import 'intermediate_levels.dart';
import 'legend_levels.dart';
import 'level_builder_helpers.dart';
import 'master_levels.dart';

/// Lightweight O(1) summary metadata for Level Select tiles (avoids generating
/// full plate/screw geometry while browsing 500 levels).
class LevelSummaryMeta {
  final int levelNumber;
  final LevelTier tier;
  final bool isBoss;
  final bool isMilestone50;
  final int chapterNumber; // 1..10

  const LevelSummaryMeta({
    required this.levelNumber,
    required this.tier,
    required this.isBoss,
    required this.isMilestone50,
    required this.chapterNumber,
  });
}

/// Deterministic 500-level campaign router & parametric silhouette remix engine.
///
/// Maps each of the 6 Vertical Tiers to its signature handcrafted art family and
/// extends each tier smoothly across all 500 levels:
/// - Beginner     (  1– 50): Handcrafted starter levels (1-8) + clean pastel glass puzzles (9-50)
/// - Intermediate ( 51–120): Handcrafted Bottles/Lotus/Wood (51-60) + Intermediate remixes (61-120)
/// - Advanced     (121–220): Handcrafted Royal Gold/Mandala (121-135) + Advanced remixes (136-220)
/// - Expert       (221–320): Handcrafted Diya/Rangoli/Monuments (221-240) + Expert remixes (241-320)
/// - Master       (321–420): Handcrafted Steel-on-Wood silhouettes (321-340) + Master remixes (341-420)
/// - Legend       (421–500): Handcrafted Ice-Seal Legend (421-440) + Grand Fusion remixes (441-500)
class Campaign500Levels {
  Campaign500Levels._();

  /// Fast O(1) metadata lookup used by LevelSelectScreen & Jump pickers.
  static LevelSummaryMeta metaFor(int levelNumber) {
    final tier = LevelTierInfo.forLevel(levelNumber);
    return LevelSummaryMeta(
      levelNumber: levelNumber,
      tier: tier,
      isBoss: LevelTierInfo.isBossLevel(levelNumber),
      isMilestone50: LevelTierInfo.isMilestone50(levelNumber),
      chapterNumber: LevelTierInfo.chapterIndexFor(levelNumber) + 1,
    );
  }

  static const Map<int, String> _milestoneNames = {
    25: 'Glass Gatekeeper',
    50: 'Beginner Crown',
    85: 'Lotus Guardian',
    120: 'Artisan Vault',
    170: 'Royal Jewel Keep',
    220: 'Palace Sovereign',
    270: 'Festival Citadel',
    320: 'Expert Monument',
    370: 'Iron Colossus',
    420: 'Master Steel Emperor',
    460: 'Frost Sovereign',
    500: 'Grand Emperor 500',
  };

  static const List<String> _adjectives = [
    'Crystal',
    'Pastel',
    'Golden',
    'Lotus',
    'Royal',
    'Festive',
    'Solar',
    'Steel',
    'Frost',
    'Imperial',
    'Astral',
    'Obsidian',
    'Celestial',
    'Radiant',
    'Eclipse',
    'Apex',
  ];

  /// Re-numbers a handcrafted blueprint into its exact target campaign level while
  /// preserving its handcrafted plates, screws, name, and mechanic hints.
  static LevelDefinition _relabel(
    LevelDefinition base, {
    required int levelNumber,
    required LevelTier tier,
    bool? overrideBoss,
  }) {
    final isBoss = overrideBoss ?? LevelTierInfo.isBossLevel(levelNumber);
    return LevelDefinition(
      levelNumber: levelNumber,
      name: base.name,
      plates: base.plates,
      screws: base.screws,
      rewardCoins: base.rewardCoins,
      tier: tier,
      isBoss: isBoss,
      mechanicHint: base.mechanicHint,
    );
  }

  /// Generates Levels 9–500 deterministically by tier family.
  /// (Levels 1–8 are served directly by [LevelGenerator]'s handcrafted tutorial set.)
  static LevelDefinition generateForCampaign(int levelNumber) {
    final tier = LevelTierInfo.forLevel(levelNumber);

    // 1. Beginner (9–50): clean pastel acrylic glass boards, 5–6 triplets, 4–5 colors
    if (tier == LevelTier.easy) {
      return _generateBeginnerRemix(levelNumber);
    }

    // 2. Intermediate (51–120): handcrafted 11–20 at 51–60, then Intermediate remixes
    if (tier == LevelTier.medium) {
      if (levelNumber <= 60) {
        return _relabel(
          IntermediateLevels.generate(levelNumber - 40),
          levelNumber: levelNumber,
          tier: LevelTier.medium,
        );
      }
      return _generateTierRemix(
        levelNumber: levelNumber,
        tier: LevelTier.medium,
        donorStart: 11,
        donorEnd: 20,
        styleCycle: const [2, 4, 2, 1], // wood & acrylic craft
        minTriplets: 6,
        maxTriplets: 8,
        minColors: 5,
        maxColors: 6,
        keyLockPairs: 0,
        frozenCount: 0,
      );
    }

    // 3. Advanced (121–220): handcrafted 21–35 at 121–135, then Advanced remixes
    if (tier == LevelTier.hard) {
      if (levelNumber <= 135) {
        return _relabel(
          AdvancedLevels.generate(levelNumber - 100),
          levelNumber: levelNumber,
          tier: LevelTier.hard,
        );
      }
      return _generateTierRemix(
        levelNumber: levelNumber,
        tier: LevelTier.hard,
        donorStart: 21,
        donorEnd: 35,
        styleCycle: const [1, 4, 1, 2], // royal gold & jewel acrylic
        minTriplets: 7,
        maxTriplets: 10,
        minColors: 6,
        maxColors: 6,
        keyLockPairs: 0,
        frozenCount: 0,
      );
    }

    // 4. Expert (221–320): handcrafted 36–55 at 221–240, then Expert remixes
    if (tier == LevelTier.expert) {
      if (levelNumber <= 240) {
        return _relabel(
          ExpertLevels.generate(levelNumber - 185),
          levelNumber: levelNumber,
          tier: LevelTier.expert,
        );
      }
      return _generateTierRemix(
        levelNumber: levelNumber,
        tier: LevelTier.expert,
        donorStart: 36,
        donorEnd: 55,
        styleCycle: const [2, 1, 4, 3], // festive wood, royal gold, rangoli glass
        minTriplets: 9,
        maxTriplets: 11,
        minColors: 6,
        maxColors: 7,
        keyLockPairs: 0,
        frozenCount: 0,
      );
    }

    // 5. Master (321–420): handcrafted Steel-on-Wood 56–75 at 321–340, then Steel-on-Wood remixes
    if (tier == LevelTier.master) {
      if (levelNumber <= 340) {
        return _relabel(
          MasterLevels.generate(levelNumber - 265),
          levelNumber: levelNumber,
          tier: LevelTier.master,
        );
      }
      return _generateTierRemix(
        levelNumber: levelNumber,
        tier: LevelTier.master,
        donorStart: 56,
        donorEnd: 75,
        styleCycle: const [0, 0, 3, 0], // brushedSteel on terracotta wood
        minTriplets: 9,
        maxTriplets: 12,
        minColors: 6,
        maxColors: 7,
        keyLockPairs: 2,
        frozenCount: 0,
      );
    }

    // 6. Legend (421–500): handcrafted Ice-Seal Legend 76–95 at 421–440, then Grand Fusion 441–500
    if (levelNumber <= 440) {
      return _relabel(
        LegendLevels.generate(levelNumber - 345),
        levelNumber: levelNumber,
        tier: LevelTier.legend,
      );
    }
    return _generateLegendGrandFusion(levelNumber);
  }

  static LevelDefinition _donorBlueprint(int donorLevel) {
    if (IntermediateLevels.handles(donorLevel)) return IntermediateLevels.generate(donorLevel);
    if (AdvancedLevels.handles(donorLevel)) return AdvancedLevels.generate(donorLevel);
    if (ExpertLevels.handles(donorLevel)) return ExpertLevels.generate(donorLevel);
    if (MasterLevels.handles(donorLevel)) return MasterLevels.generate(donorLevel);
    return LegendLevels.generate(donorLevel);
  }

  static LevelDefinition _generateBeginnerRemix(int levelNumber) {
    final isBoss = LevelTierInfo.isBossLevel(levelNumber);
    // Use Intermediate (11–20) clean geometric silhouettes scaled gently down for Beginners
    final donorLevel = 11 + ((levelNumber - 9) * 3) % 10;
    final donor = IntermediateLevels.generate(donorLevel);
    final mirrorX = (levelNumber % 2 == 1) && donor.plates.every((p) => p.shape != PlateShapeType.arc);
    final remixed = _remixPlates(
      donor.plates,
      levelNumber: levelNumber,
      styleMode: 4, // crisp pastel translucent acrylic glass
      mirrorX: mirrorX,
    );
    final maxCap = _estimateSafeTriplets(remixed);
    final upper = math.max(5, maxCap);
    final triplets = (isBoss ? 7 : (5 + (levelNumber % 3 == 0 ? 1 : 0))).clamp(5, upper).toInt();
    final colors = levelNumber < 25 ? 4 : 5;
    final name = _milestoneNames[levelNumber] ?? _buildName(levelNumber, donor.name, LevelTier.easy);

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: levelNumber,
      name: name,
      tier: LevelTier.easy,
      plates: remixed,
      screwTriplets: triplets,
      colorCount: colors,
      rewardCoins: isBoss ? 110 : (55 + (levelNumber ~/ 5) * 4),
      seed: 10000 + levelNumber * 97,
      isBoss: isBoss,
      mechanicHint: isBoss ? 'Beginner Boss — Clear all glass plates to advance!' : null,
    );
  }

  static LevelDefinition _generateTierRemix({
    required int levelNumber,
    required LevelTier tier,
    required int donorStart,
    required int donorEnd,
    required List<int> styleCycle,
    required int minTriplets,
    required int maxTriplets,
    required int minColors,
    required int maxColors,
    required int keyLockPairs,
    required int frozenCount,
  }) {
    final isBoss = LevelTierInfo.isBossLevel(levelNumber);
    final isMilestone = LevelTierInfo.isMilestone50(levelNumber);
    final donorCount = donorEnd - donorStart + 1;
    // Stride coprime-ish so adjacent levels pick visually different silhouettes
    final offset = levelNumber - tier.startLevel;
    final donorLevel = donorStart + ((offset * 7 + (offset ~/ donorCount) * 3) % donorCount);
    final donor = _donorBlueprint(donorLevel);

    final styleMode = styleCycle[offset % styleCycle.length];
    final mirrorX = (levelNumber % 3 == 1) && donor.plates.every((p) => p.shape != PlateShapeType.arc);
    final remixed = _remixPlates(
      donor.plates,
      levelNumber: levelNumber,
      styleMode: styleMode,
      mirrorX: mirrorX,
    );

    final wave = levelNumber % 10;
    final maxCap = _estimateSafeTriplets(remixed);
    int targetTriplets;
    if (isBoss || isMilestone) {
      targetTriplets = maxTriplets;
    } else if (wave == 9) {
      targetTriplets = minTriplets; // breather level
    } else {
      final span = math.max(1, maxTriplets - minTriplets + 1);
      targetTriplets = minTriplets + ((wave + offset ~/ 10) % span);
    }

    final upper = math.max(3, math.min(maxTriplets, maxCap));
    final lower = math.min(minTriplets, upper);
    final safeTriplets = targetTriplets.clamp(lower, upper).toInt();
    final colors = (isBoss || wave >= 5) ? maxColors : minColors;
    final locks = keyLockPairs > 0 ? (isBoss ? keyLockPairs : math.max(1, keyLockPairs - (wave == 9 ? 1 : 0))) : 0;
    final name = _milestoneNames[levelNumber] ?? _buildName(levelNumber, donor.name, tier);
    final reward = (80 + tier.index * 30 + (isBoss ? 65 : (wave * 3)));

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: levelNumber,
      name: name,
      tier: tier,
      plates: remixed,
      screwTriplets: safeTriplets,
      colorCount: colors,
      rewardCoins: reward,
      seed: 20000 + levelNumber * 131,
      keyLockPairs: locks,
      frozenCount: frozenCount,
      isBoss: isBoss,
      mechanicHint: _hintFor(levelNumber, tier, isBoss, isMilestone),
    );
  }

  static LevelDefinition _generateLegendGrandFusion(int levelNumber) {
    final isBoss = LevelTierInfo.isBossLevel(levelNumber);
    final isMilestone = LevelTierInfo.isMilestone50(levelNumber);
    final wave = levelNumber % 10;

    // Pool of all 66 elite handcrafted silhouettes across Advanced, Expert, Master & Legend
    const eliteDonors = [
      56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75,
      36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55,
      76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95,
      25, 27, 29, 31, 33, 35,
    ];

    final poolIdx = ((levelNumber - 441) * 19 + (levelNumber ~/ 25) * 5) % eliteDonors.length;
    final donorLevel = levelNumber == 500 ? 95 : eliteDonors[poolIdx];
    final donor = _donorBlueprint(donorLevel);

    final styleMode = (levelNumber + (levelNumber ~/ 10)) % 5;
    final mirrorX = (levelNumber % 3 == 1) && donor.plates.every((p) => p.shape != PlateShapeType.arc);
    final remixed = _remixPlates(
      donor.plates,
      levelNumber: levelNumber,
      styleMode: styleMode,
      mirrorX: mirrorX,
    );

    final maxCap = _estimateSafeTriplets(remixed);
    final targetTriplets = levelNumber == 500
        ? 16
        : (isBoss ? 15 : (wave == 9 ? 12 : 12 + (wave % 3)));
    final upper = math.max(6, math.min(16, maxCap));
    final lower = math.min(11, upper);
    final safeTriplets = targetTriplets.clamp(lower, upper).toInt();
    final colors = (levelNumber == 500 || isBoss || wave >= 3) ? 8 : 7;
    final locks = levelNumber == 500 ? 4 : (isBoss ? 3 : 2);
    final frozen = levelNumber == 500 ? 8 : (isBoss ? 6 : 4 + (wave % 3));

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: levelNumber,
      name: _milestoneNames[levelNumber] ?? _buildName(levelNumber, donor.name, LevelTier.legend),
      tier: LevelTier.legend,
      plates: remixed,
      screwTriplets: safeTriplets,
      colorCount: colors,
      rewardCoins: levelNumber == 500 ? 500 : (isBoss ? 320 : 230 + wave * 4),
      seed: 96000 + levelNumber * 137,
      keyLockPairs: locks,
      frozenCount: frozen,
      isBoss: isBoss,
      mechanicHint: _hintFor(levelNumber, LevelTier.legend, isBoss, isMilestone),
    );
  }

  static int _estimateSafeTriplets(List<PlateSpec> plates) {
    int totalAnchors = 0;
    for (final p in plates) {
      final minDim = math.min(p.size.width, p.size.height);
      final cap = minDim < 55 ? 2 : (minDim < 110 ? 3 : 4);
      totalAnchors += cap;
    }
    return math.max(5, totalAnchors ~/ 3);
  }

  static List<PlateSpec> _remixPlates(
    List<PlateSpec> source, {
    required int levelNumber,
    required int styleMode,
    required bool mirrorX,
  }) {
    const acrylicPalette = [
      PlatePalette.skyBlue,
      PlatePalette.mintGreen,
      PlatePalette.softPink,
      PlatePalette.warmYellow,
      PlatePalette.lavender,
      PlatePalette.coral,
      PlatePalette.teal,
    ];
    const steelPalette = [
      PlatePalette.steelLight,
      PlatePalette.steelMid,
      PlatePalette.steelDark,
    ];
    const woodPalette = [
      PlatePalette.woodLight,
      PlatePalette.woodOak,
      PlatePalette.woodWalnut,
      PlatePalette.woodTerracotta,
    ];
    const goldPalette = [
      PlatePalette.royalGold,
      PlatePalette.royalCobalt,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.coral,
    ];

    final maxLayer = source.fold<int>(0, (m, p) => math.max(m, p.layer));
    final colorShift = (levelNumber * 3) % acrylicPalette.length;

    return List<PlateSpec>.generate(source.length, (i) {
      final p = source[i];
      final isBaseLayer = p.layer <= 1;
      final isTopLayer = p.layer >= maxLayer - 1;

      Color color;
      PlateMaterial material;

      switch (styleMode) {
        case 0:
          // Brushed Steel bolted over Carved Terracotta Wood
          if (isBaseLayer) {
            material = PlateMaterial.woodPlank;
            color = PlatePalette.woodTerracotta;
          } else {
            material = PlateMaterial.brushedSteel;
            color = steelPalette[(i + colorShift) % steelPalette.length];
          }
          break;
        case 1:
          // Royal Gold Filigree & Jewel Acrylic
          if (isBaseLayer || isTopLayer) {
            material = PlateMaterial.royalGold;
            color = PlatePalette.royalGold;
          } else {
            material = PlateMaterial.acrylicGlass;
            color = goldPalette[(i + colorShift) % goldPalette.length];
          }
          break;
        case 2:
          // Warm Carved Wood Lattice with Glass Accents
          if (i % 3 == 2 && !isBaseLayer) {
            material = PlateMaterial.acrylicGlass;
            color = acrylicPalette[(i + colorShift) % acrylicPalette.length];
          } else {
            material = PlateMaterial.woodPlank;
            color = woodPalette[(i + colorShift) % woodPalette.length];
          }
          break;
        case 3:
          // Grand Multi-Material Fusion (Wood Base -> Steel Mid -> Gold/Glass Crown)
          if (isBaseLayer) {
            material = PlateMaterial.woodPlank;
            color = PlatePalette.woodWalnut;
          } else if (isTopLayer) {
            material = PlateMaterial.royalGold;
            color = PlatePalette.royalGold;
          } else if (i.isEven) {
            material = PlateMaterial.brushedSteel;
            color = steelPalette[i % steelPalette.length];
          } else {
            material = PlateMaterial.acrylicGlass;
            color = acrylicPalette[(i + colorShift) % acrylicPalette.length];
          }
          break;
        default:
          // Vibrant Translucent Crystal Acrylic
          material = PlateMaterial.acrylicGlass;
          color = isBaseLayer
              ? PlatePalette.greyBase
              : acrylicPalette[(i + colorShift) % acrylicPalette.length];
          break;
      }

      final center = mirrorX ? Offset(-p.center.dx, p.center.dy) : p.center;
      final angle = mirrorX ? -p.initialAngle : p.initialAngle;

      return PlateSpec(
        id: 'c${levelNumber}_$i',
        shape: p.shape,
        center: center,
        size: p.size,
        initialAngle: angle,
        layer: p.layer,
        color: color,
        material: material,
        startAngle: p.startAngle,
        sweepAngle: p.sweepAngle,
        arcThickness: p.arcThickness,
      );
    });
  }

  static String _buildName(int levelNumber, String donorName, LevelTier tier) {
    final words = donorName.split(' ');
    final motif = words.isNotEmpty ? words.last : 'Vault';
    final adj = _adjectives[(levelNumber + tier.index * 3) % _adjectives.length];
    return '$adj $motif';
  }

  static String? _hintFor(int levelNumber, LevelTier tier, bool isBoss, bool isMilestone) {
    if (levelNumber == 500) {
      return 'LEVEL 500 GRAND FINALE — Conquer the Emperor Vault!';
    }
    if (isMilestone) {
      return 'Milestone $levelNumber Boss — Clear for bonus coins & free booster!';
    }
    if (levelNumber == tier.startLevel) {
      return '${tier.displayTitle} Tier — ${tier.tagline}';
    }
    if (isBoss) {
      return '${tier.displayTitle} Boss — Conquer this layered vault!';
    }
    return null;
  }
}
