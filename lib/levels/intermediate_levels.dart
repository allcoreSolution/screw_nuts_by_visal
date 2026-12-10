import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'level_builder_helpers.dart';

/// 10 handcrafted artistic Intermediate-tier levels (Levels 11-20).
/// Inspired by the 7 iconic designs: Message Bottle, Wooden Pinwheel, Pastel Lotus,
/// Dreamcatcher, Royal Gold Pendant, Frosted Glass Mosaic, and Cozy Nursery.
class IntermediateLevels {
  IntermediateLevels._();

  static bool handles(int levelNumber) => levelNumber >= 11 && levelNumber <= 20;

  static LevelDefinition generate(int levelNumber) {
    switch (levelNumber) {
      case 11:
        return _i11MessageBottle();
      case 12:
        return _i12WoodenStarburst();
      case 13:
        return _i13PastelLotus();
      case 14:
        return _i14NauticalAnchor();
      case 15:
        return _i15DreamcatcherWeb();
      case 16:
        return _i16RoyalPendant();
      case 17:
        return _i17FrostedMosaic();
      case 18:
        return _i18CozyNursery();
      case 19:
        return _i19LotusPinwheel();
      case 20:
        return _i20GrandBottleVault();
      default:
        return _i11MessageBottle();
    }
  }

  /// Level 11: Message Bottle (Design 3) — Bottle walls, collar, waves & inner compass.
  static LevelDefinition _i11MessageBottle() {
    const plates = [
      PlateSpec(id: 'i11_base', shape: PlateShapeType.roundedRect, center: Offset(0, 128), size: Size(176, 30), layer: 0, color: PlatePalette.lavender),
      PlateSpec(id: 'i11_left', shape: PlateShapeType.pillBar, center: Offset(-74, 34), size: Size(28, 184), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'i11_right', shape: PlateShapeType.pillBar, center: Offset(74, 34), size: Size(28, 184), layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'i11_sh_l', shape: PlateShapeType.pillBar, center: Offset(-46, -68), size: Size(28, 92), initialAngle: 0.62, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i11_sh_r', shape: PlateShapeType.pillBar, center: Offset(46, -68), size: Size(28, 92), initialAngle: -0.62, layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'i11_cap', shape: PlateShapeType.pillBar, center: Offset(0, -118), size: Size(88, 30), layer: 5, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'i11_wave', shape: PlateShapeType.arc, center: Offset(0, 96), size: Size(128, 90), layer: 6, color: PlatePalette.teal, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.84, arcThickness: 28),
      PlateSpec(id: 'i11_sun', shape: PlateShapeType.diamond, center: Offset(0, 12), size: Size(106, 106), layer: 7, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 11,
      name: 'Message Bottle',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 6,
      colorCount: 5,
      rewardCoins: 65,
      seed: 1101,
    );
  }

  /// Level 12: Wooden Starburst (Design 1) — Warm wood planks locked by square wooden frame.
  static LevelDefinition _i12WoodenStarburst() {
    final woodShades = [
      PlatePalette.woodWalnut,
      PlatePalette.woodOak,
      PlatePalette.woodLight,
      PlatePalette.woodOak,
      PlatePalette.woodWalnut,
      PlatePalette.woodLight,
    ];
    final plates = <PlateSpec>[];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 6;
      plates.add(
        PlateSpec(
          id: 'i12_spoke_$i',
          shape: PlateShapeType.pillBar,
          center: Offset.zero,
          size: const Size(222, 32),
          initialAngle: a,
          layer: i,
          color: woodShades[i],
          material: PlateMaterial.woodPlank,
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'i12_top', shape: PlateShapeType.pillBar, center: Offset(0, -56), size: Size(146, 30), layer: 6, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'i12_bot', shape: PlateShapeType.pillBar, center: Offset(0, 56), size: Size(146, 30), layer: 7, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'i12_dia', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(108, 108), layer: 8, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 12,
      name: 'Wooden Starburst',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 6,
      colorCount: 5,
      rewardCoins: 68,
      seed: 1202,
    );
  }

  /// Level 13: Pastel Lotus (Design 2) — Concentric lavender, pink & sky-blue petals.
  static LevelDefinition _i13PastelLotus() {
    final petalColors = [
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'i13_ring', shape: PlateShapeType.ring, center: Offset.zero, size: Size(224, 224), layer: 0, color: PlatePalette.lotusViolet, arcThickness: 36),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'i13_petal_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 56, math.sin(a) * 56),
          size: const Size(64, 108),
          initialAngle: a + math.pi / 2,
          layer: 1 + i,
          color: petalColors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'i13_core', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(102, 98), layer: 7, color: PlatePalette.skyBlue));
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 13,
      name: 'Pastel Lotus',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 6,
      colorCount: 5,
      rewardCoins: 70,
      seed: 1303,
    );
  }

  /// Level 14: Nautical Anchor (Design 3 variant) — Bottle compass & anchor arcs.
  static LevelDefinition _i14NauticalAnchor() {
    const plates = [
      PlateSpec(id: 'i14_ring', shape: PlateShapeType.ring, center: Offset(0, -14), size: Size(192, 192), layer: 0, color: PlatePalette.skyBlue, arcThickness: 34),
      PlateSpec(id: 'i14_stem', shape: PlateShapeType.pillBar, center: Offset(0, 8), size: Size(34, 214), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'i14_arm', shape: PlateShapeType.arc, center: Offset(0, 38), size: Size(172, 140), layer: 2, color: PlatePalette.coral, startAngle: math.pi * 0.12, sweepAngle: math.pi * 0.76, arcThickness: 32),
      PlateSpec(id: 'i14_bar', shape: PlateShapeType.pillBar, center: Offset(0, -56), size: Size(144, 32), layer: 3, color: PlatePalette.warmYellow),
      PlateSpec(id: 'i14_p1', shape: PlateShapeType.petal, center: Offset(-46, -10), size: Size(56, 104), initialAngle: -0.78, layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i14_p2', shape: PlateShapeType.petal, center: Offset(46, -10), size: Size(56, 104), initialAngle: 0.78, layer: 5, color: PlatePalette.softPink),
      PlateSpec(id: 'i14_cap', shape: PlateShapeType.circle, center: Offset(0, -102), size: Size(76, 76), layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'i14_hub', shape: PlateShapeType.diamond, center: Offset(0, 4), size: Size(98, 98), layer: 7, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 14,
      name: 'Nautical Anchor',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 7,
      colorCount: 5,
      rewardCoins: 72,
      seed: 1404,
    );
  }

  /// Level 15: Dreamcatcher Web (Design 5) — Violet circular hoop, rainbow web & 3 feathers!
  static LevelDefinition _i15DreamcatcherWeb() {
    const plates = [
      PlateSpec(id: 'i15_hoop', shape: PlateShapeType.ring, center: Offset(0, -24), size: Size(204, 204), layer: 0, color: PlatePalette.lavender, arcThickness: 30),
      PlateSpec(id: 'i15_f_l', shape: PlateShapeType.petal, center: Offset(-64, 104), size: Size(48, 86), initialAngle: 0.18, layer: 1, color: PlatePalette.coral),
      PlateSpec(id: 'i15_f_c', shape: PlateShapeType.petal, center: Offset(0, 112), size: Size(50, 92), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'i15_f_r', shape: PlateShapeType.petal, center: Offset(64, 104), size: Size(48, 86), initialAngle: -0.18, layer: 3, color: PlatePalette.teal),
      PlateSpec(id: 'i15_web1', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(154, 154), layer: 4, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.85, sweepAngle: math.pi * 0.9, arcThickness: 28),
      PlateSpec(id: 'i15_web2', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(154, 154), layer: 5, color: PlatePalette.mintGreen, startAngle: math.pi * 0.15, sweepAngle: math.pi * 0.9, arcThickness: 28),
      PlateSpec(id: 'i15_bar1', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(168, 28), initialAngle: 0.55, layer: 6, color: PlatePalette.softPink),
      PlateSpec(id: 'i15_bar2', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(168, 28), initialAngle: -0.55, layer: 7, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 15,
      name: 'Dreamcatcher Web',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 7,
      colorCount: 5,
      rewardCoins: 75,
      seed: 1505,
    );
  }

  /// Level 16: Royal Pendant (Design 4) — Concentric golden & cobalt jewel rings + top clasp.
  static LevelDefinition _i16RoyalPendant() {
    const plates = [
      PlateSpec(id: 'i16_outer', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(220, 220), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 34),
      PlateSpec(id: 'i16_clasp', shape: PlateShapeType.circle, center: Offset(0, -110), size: Size(72, 72), layer: 1, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'i16_blue1', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(176, 176), layer: 2, color: PlatePalette.royalCobalt, arcThickness: 32),
      PlateSpec(id: 'i16_gold2', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(134, 134), layer: 3, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 28),
      PlateSpec(id: 'i16_gem_l', shape: PlateShapeType.petal, center: Offset(-74, 18), size: Size(48, 72), layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i16_gem_r', shape: PlateShapeType.petal, center: Offset(74, 18), size: Size(48, 72), layer: 5, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i16_cross', shape: PlateShapeType.pillBar, center: Offset(0, 18), size: Size(164, 30), initialAngle: -0.42, layer: 6, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'i16_ruby', shape: PlateShapeType.petal, center: Offset(0, 18), size: Size(72, 92), layer: 7, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 16,
      name: 'Royal Pendant',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 7,
      colorCount: 6,
      rewardCoins: 78,
      seed: 1606,
    );
  }

  /// Level 17: Frosted Mosaic (Design 6) — Rounded square frosted vault over diagonal strips.
  static LevelDefinition _i17FrostedMosaic() {
    const plates = [
      PlateSpec(id: 'i17_base', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(216, 216), layer: 0, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'i17_d1', shape: PlateShapeType.pillBar, center: Offset(-40, -40), size: Size(164, 32), initialAngle: -0.78, layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'i17_d2', shape: PlateShapeType.pillBar, center: Offset(40, 40), size: Size(164, 32), initialAngle: -0.78, layer: 2, color: PlatePalette.lavender),
      PlateSpec(id: 'i17_d3', shape: PlateShapeType.pillBar, center: Offset(40, -40), size: Size(164, 32), initialAngle: 0.78, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i17_d4', shape: PlateShapeType.pillBar, center: Offset(-40, 40), size: Size(164, 32), initialAngle: 0.78, layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'i17_top1', shape: PlateShapeType.roundedRect, center: Offset(0, -46), size: Size(184, 62), layer: 5, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'i17_top2', shape: PlateShapeType.roundedRect, center: Offset(0, 46), size: Size(184, 62), layer: 6, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'i17_seal', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(118, 118), layer: 7, color: PlatePalette.lavender),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 17,
      name: 'Frosted Mosaic',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 7,
      colorCount: 6,
      rewardCoins: 80,
      seed: 1707,
    );
  }

  /// Level 18: Cozy Nursery (Design 7) — Striped crib bars, floating clouds & star mobile.
  static LevelDefinition _i18CozyNursery() {
    const plates = [
      PlateSpec(id: 'i18_bed', shape: PlateShapeType.roundedRect, center: Offset(0, 88), size: Size(216, 40), layer: 0, color: PlatePalette.softPink),
      PlateSpec(id: 'i18_rail1', shape: PlateShapeType.pillBar, center: Offset(-74, 34), size: Size(30, 126), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'i18_rail2', shape: PlateShapeType.pillBar, center: Offset(-24, 34), size: Size(30, 126), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'i18_rail3', shape: PlateShapeType.pillBar, center: Offset(24, 34), size: Size(30, 126), layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i18_rail4', shape: PlateShapeType.pillBar, center: Offset(74, 34), size: Size(30, 126), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'i18_toprail', shape: PlateShapeType.pillBar, center: Offset(0, -20), size: Size(220, 32), layer: 5, color: PlatePalette.skyBlue),
      PlateSpec(id: 'i18_cloud', shape: PlateShapeType.roundedRect, center: Offset(-54, -84), size: Size(106, 52), layer: 6, color: PlatePalette.skyBlue),
      PlateSpec(id: 'i18_mobile', shape: PlateShapeType.arc, center: Offset(42, -74), size: Size(116, 108), layer: 7, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.95, sweepAngle: math.pi * 0.95, arcThickness: 28),
      PlateSpec(id: 'i18_star', shape: PlateShapeType.diamond, center: Offset(42, -56), size: Size(76, 76), layer: 8, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 18,
      name: 'Cozy Nursery',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 7,
      colorCount: 6,
      rewardCoins: 82,
      seed: 1808,
    );
  }

  /// Level 19: Lotus Pinwheel (Design 1 × Design 2 fusion) — Wooden spokes + pastel lotus petals.
  static LevelDefinition _i19LotusPinwheel() {
    final plates = <PlateSpec>[
      const PlateSpec(id: 'i19_w1', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(228, 30), initialAngle: 0, layer: 0, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'i19_w2', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(228, 30), initialAngle: math.pi / 3, layer: 1, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'i19_w3', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(228, 30), initialAngle: -math.pi / 3, layer: 2, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
    ];
    final pColors = [
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + math.pi / 6;
      plates.add(
        PlateSpec(
          id: 'i19_p_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 58, math.sin(a) * 58),
          size: const Size(58, 102),
          initialAngle: a + math.pi / 2,
          layer: 3 + i,
          color: pColors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'i19_hub', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(104, 100), layer: 9, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank));
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 19,
      name: 'Lotus Pinwheel',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 8,
      colorCount: 6,
      rewardCoins: 85,
      seed: 1909,
    );
  }

  /// Level 20: Grand Bottle Vault (Intermediate Finale!) — Full Design 3 bottle with sunburst & anchor.
  static LevelDefinition _i20GrandBottleVault() {
    const plates = [
      PlateSpec(id: 'i20_base', shape: PlateShapeType.pillBar, center: Offset(0, 128), size: Size(184, 30), layer: 0, color: PlatePalette.lavender),
      PlateSpec(id: 'i20_l', shape: PlateShapeType.pillBar, center: Offset(-78, 36), size: Size(28, 186), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'i20_r', shape: PlateShapeType.pillBar, center: Offset(78, 36), size: Size(28, 186), layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'i20_shl', shape: PlateShapeType.pillBar, center: Offset(-46, -68), size: Size(28, 94), initialAngle: 0.64, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'i20_shr', shape: PlateShapeType.pillBar, center: Offset(46, -68), size: Size(28, 94), initialAngle: -0.64, layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'i20_cap', shape: PlateShapeType.pillBar, center: Offset(0, -118), size: Size(92, 30), layer: 5, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'i20_wave', shape: PlateShapeType.arc, center: Offset(0, 104), size: Size(138, 86), layer: 6, color: PlatePalette.teal, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.84, arcThickness: 28),
      PlateSpec(id: 'i20_anchor', shape: PlateShapeType.arc, center: Offset(0, 52), size: Size(124, 94), layer: 7, color: PlatePalette.coral, startAngle: math.pi * 0.12, sweepAngle: math.pi * 0.76, arcThickness: 28),
      PlateSpec(id: 'i20_sun_ring', shape: PlateShapeType.ring, center: Offset(0, -4), size: Size(118, 118), layer: 8, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 26),
      PlateSpec(id: 'i20_sun_core', shape: PlateShapeType.cross, center: Offset(0, -4), size: Size(112, 112), initialAngle: 0.78, layer: 9, color: PlatePalette.softPink),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 20,
      name: 'Grand Bottle Vault',
      tier: LevelTier.medium,
      plates: plates,
      screwTriplets: 8,
      colorCount: 6,
      rewardCoins: 95,
      seed: 2010,
      mechanicHint: 'Intermediate Finale — Clear to unlock Royal Palace Theme!',
    );
  }
}
