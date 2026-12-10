import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'level_builder_helpers.dart';

/// 20 handcrafted artistic Expert-tier levels (Levels 36-55).
/// Directly showcases all 8 festive, floral & monument designs:
/// Curved Wooden Knot, Glowing Diwali Diya, Vibrant Festival Rangoli, Blooming Lotus,
/// Pastel Scalloped Rangoli, Character with Flower, Flower Bouquet, Suspension Bridge,
/// and Leaning Tower of Pisa.
class ExpertLevels {
  ExpertLevels._();

  static bool handles(int levelNumber) => levelNumber >= 36 && levelNumber <= 55;

  static LevelDefinition generate(int levelNumber) {
    switch (levelNumber) {
      case 36:
        return _e36CurvedWoodKnot();
      case 37:
        return _e37FestiveDiya();
      case 38:
        return _e38FestivalRangoli();
      case 39:
        return _e39BloomingLotus();
      case 40:
        return _e40FlowerBouquet();
      case 41:
        return _e41TurbanAndBlossom();
      case 42:
        return _e42PastelRangoli();
      case 43:
        return _e43SuspensionBridge();
      case 44:
        return _e44LeaningTower();
      case 45:
        return _e45GrandDiyaBoss();
      case 46:
        return _e46CelticWoodWeave();
      case 47:
        return _e47LotusSanctuary();
      case 48:
        return _e48RoyalBouquet();
      case 49:
        return _e49RangoliLantern();
      case 50:
        return _e50GrandBridgeVault();
      case 51:
        return _e51FloralPortrait();
      case 52:
        return _e52PrismRangoli();
      case 53:
        return _e53TiltedBellTower();
      case 54:
        return _e54WalnutRangoliKnot();
      case 55:
        return _e55MonumentCrestBoss();
      default:
        return _e36CurvedWoodKnot();
    }
  }

  /// Level 36: Design 1 — Curved Wooden Knot (interwoven oak & walnut C-arcs over wood slats!).
  static LevelDefinition _e36CurvedWoodKnot() {
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e36_base', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(216, 212), layer: 0, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'e36_s1', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(222, 28), initialAngle: 0.42, layer: 1, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'e36_s2', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(222, 28), initialAngle: -0.42, layer: 2, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'e36_s3', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(222, 28), initialAngle: math.pi / 2, layer: 3, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'e36_arc_$i',
          shape: PlateShapeType.arc,
          center: Offset(math.cos(a) * 34, math.sin(a) * 34),
          size: const Size(164, 164),
          layer: 4 + i,
          color: i.isEven ? PlatePalette.woodLight : PlatePalette.woodOak,
          material: PlateMaterial.woodPlank,
          startAngle: a + 0.35,
          sweepAngle: math.pi * 0.78,
          arcThickness: 28,
        ),
      );
    }
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 36,
      name: 'Curved Wood Knot',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 100,
      seed: 3611,
      mechanicHint: 'Welcome to Expert Tier — Festive & Monument Puzzles!',
    );
  }

  /// Level 37: Design 2 — Festive Glowing Diwali Diya Lamp!
  static LevelDefinition _e37FestiveDiya() {
    const plates = [
      PlateSpec(id: 'e37_halo', shape: PlateShapeType.circle, center: Offset(0, -68), size: Size(124, 124), layer: 0, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e37_base', shape: PlateShapeType.arc, center: Offset(0, 56), size: Size(192, 126), layer: 1, color: PlatePalette.warmYellow, startAngle: math.pi * 0.06, sweepAngle: math.pi * 0.88, arcThickness: 30),
      PlateSpec(id: 'e37_scroll_l', shape: PlateShapeType.arc, center: Offset(-84, 34), size: Size(96, 110), layer: 2, color: PlatePalette.lavender, startAngle: math.pi * 0.45, sweepAngle: math.pi * 1.15, arcThickness: 26),
      PlateSpec(id: 'e37_scroll_r', shape: PlateShapeType.arc, center: Offset(84, 34), size: Size(96, 110), layer: 3, color: PlatePalette.lavender, startAngle: -math.pi * 0.60, sweepAngle: math.pi * 1.15, arcThickness: 26),
      PlateSpec(id: 'e37_bowl', shape: PlateShapeType.trapezoid, center: Offset(0, 44), size: Size(188, 92), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e37_rim', shape: PlateShapeType.pillBar, center: Offset(0, 2), size: Size(198, 28), layer: 5, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e37_band', shape: PlateShapeType.pillBar, center: Offset(0, 74), size: Size(168, 26), layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'e37_flower', shape: PlateShapeType.flower, center: Offset(0, 44), size: Size(88, 88), layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e37_flame_out', shape: PlateShapeType.petal, center: Offset(0, -76), size: Size(76, 134), layer: 8, color: PlatePalette.coral),
      PlateSpec(id: 'e37_flame_in', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(48, 96), layer: 9, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 37,
      name: 'Festive Diya',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 105,
      seed: 3712,
    );
  }

  /// Level 38: Design 3 — Vibrant Multi-Layer Festival Rangoli Wheel!
  static LevelDefinition _e38FestivalRangoli() {
    final outerColors = [
      PlatePalette.lotusPink,
      PlatePalette.warmYellow,
      PlatePalette.teal,
      PlatePalette.coral,
      PlatePalette.lotusViolet,
      PlatePalette.warmYellow,
      PlatePalette.skyBlue,
      PlatePalette.lotusPink,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e38_base', shape: PlateShapeType.circle, center: Offset.zero, size: Size(232, 232), layer: 0, color: PlatePalette.lotusViolet),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      plates.add(
        PlateSpec(
          id: 'e38_petal_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 68, math.sin(a) * 68),
          size: const Size(52, 102),
          initialAngle: a + math.pi / 2,
          layer: 1 + i,
          color: outerColors[i],
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'e38_ring', shape: PlateShapeType.ring, center: Offset.zero, size: Size(146, 146), layer: 9, color: PlatePalette.lavender, arcThickness: 28),
      PlateSpec(id: 'e38_core', shape: PlateShapeType.flower, center: Offset.zero, size: Size(98, 98), layer: 10, color: PlatePalette.lotusPink),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 38,
      name: 'Festival Rangoli',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 105,
      seed: 3813,
    );
  }

  /// Level 39: Design 4 — Blooming Lotus Flower on Wooden Pedestal!
  static LevelDefinition _e39BloomingLotus() {
    const plates = [
      PlateSpec(id: 'e39_pedestal', shape: PlateShapeType.arc, center: Offset(0, 74), size: Size(134, 94), layer: 0, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank, startAngle: math.pi * 0.08, sweepAngle: math.pi * 0.84, arcThickness: 30),
      PlateSpec(id: 'e39_leaf_l', shape: PlateShapeType.petal, center: Offset(-54, 72), size: Size(54, 96), initialAngle: -2.25, layer: 1, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e39_leaf_r', shape: PlateShapeType.petal, center: Offset(54, 72), size: Size(54, 96), initialAngle: 2.25, layer: 2, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e39_out_l', shape: PlateShapeType.petal, center: Offset(-74, 24), size: Size(56, 122), initialAngle: -1.35, layer: 3, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e39_out_r', shape: PlateShapeType.petal, center: Offset(74, 24), size: Size(56, 122), initialAngle: 1.35, layer: 4, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e39_mid_l', shape: PlateShapeType.petal, center: Offset(-68, -22), size: Size(56, 124), initialAngle: -0.95, layer: 5, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e39_mid_r', shape: PlateShapeType.petal, center: Offset(68, -22), size: Size(56, 124), initialAngle: 0.95, layer: 6, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e39_top', shape: PlateShapeType.petal, center: Offset(0, -64), size: Size(68, 128), layer: 7, color: PlatePalette.coral),
      PlateSpec(id: 'e39_bot', shape: PlateShapeType.petal, center: Offset(0, 56), size: Size(64, 116), initialAngle: math.pi, layer: 8, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e39_core', shape: PlateShapeType.flower, center: Offset(0, -2), size: Size(106, 106), layer: 9, color: PlatePalette.lotusPink),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 39,
      name: 'Blooming Lotus',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 110,
      seed: 3914,
    );
  }

  /// Level 40: Design 7 — Flower Bouquet Cone with 5 Scalloped Blossoms!
  static LevelDefinition _e40FlowerBouquet() {
    const plates = [
      PlateSpec(id: 'e40_leaf_l', shape: PlateShapeType.petal, center: Offset(-82, -16), size: Size(62, 118), initialAngle: -0.62, layer: 0, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e40_leaf_r', shape: PlateShapeType.petal, center: Offset(82, -16), size: Size(62, 118), initialAngle: 0.62, layer: 1, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e40_cone', shape: PlateShapeType.trapezoid, center: Offset(0, 46), size: Size(174, 134), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e40_ribbon', shape: PlateShapeType.roundedRect, center: Offset(0, 112), size: Size(72, 68), layer: 3, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e40_fl_tl', shape: PlateShapeType.flower, center: Offset(-40, -76), size: Size(92, 92), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e40_fl_tr', shape: PlateShapeType.flower, center: Offset(40, -76), size: Size(92, 92), layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'e40_fl_ml', shape: PlateShapeType.flower, center: Offset(-62, -24), size: Size(94, 94), layer: 6, color: PlatePalette.lotusViolet),
      PlateSpec(id: 'e40_fl_mr', shape: PlateShapeType.flower, center: Offset(62, -24), size: Size(94, 94), layer: 7, color: PlatePalette.coral),
      PlateSpec(id: 'e40_fl_c', shape: PlateShapeType.flower, center: Offset(0, -34), size: Size(98, 98), layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e40_band', shape: PlateShapeType.pillBar, center: Offset(0, 68), size: Size(116, 28), layer: 9, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 40,
      name: 'Flower Bouquet',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 112,
      seed: 4015,
    );
  }

  /// Level 41: Design 6 — Cute Character Portrait with Striped Turban & Red Blossom!
  static LevelDefinition _e41TurbanAndBlossom() {
    const plates = [
      PlateSpec(id: 'e41_tail', shape: PlateShapeType.roundedRect, center: Offset(74, 0), size: Size(62, 108), initialAngle: -0.25, layer: 0, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e41_dress', shape: PlateShapeType.trapezoid, center: Offset(10, 74), size: Size(156, 122), initialAngle: math.pi, layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'e41_face', shape: PlateShapeType.circle, center: Offset(-12, -22), size: Size(146, 146), layer: 2, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'e41_turban1', shape: PlateShapeType.arc, center: Offset(8, -56), size: Size(164, 140), layer: 3, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.86, arcThickness: 36),
      PlateSpec(id: 'e41_turban2', shape: PlateShapeType.pillBar, center: Offset(-2, -74), size: Size(182, 42), initialAngle: 0.42, layer: 4, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e41_turban3', shape: PlateShapeType.pillBar, center: Offset(-8, -56), size: Size(176, 36), initialAngle: 0.46, layer: 5, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e41_ear', shape: PlateShapeType.ring, center: Offset(38, 6), size: Size(56, 56), layer: 6, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 18),
      PlateSpec(id: 'e41_sleeve', shape: PlateShapeType.pillBar, center: Offset(14, 72), size: Size(116, 48), initialAngle: -0.78, layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e41_leaf', shape: PlateShapeType.petal, center: Offset(-74, 96), size: Size(44, 76), initialAngle: -1.1, layer: 8, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e41_flower', shape: PlateShapeType.flower, center: Offset(-68, 64), size: Size(98, 98), layer: 9, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 41,
      name: 'Turban & Blossom',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 115,
      seed: 4116,
    );
  }

  /// Level 42: Design 5 — Pastel Scalloped Rangoli Disc!
  static LevelDefinition _e42PastelRangoli() {
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e42_outer', shape: PlateShapeType.ring, center: Offset.zero, size: Size(236, 236), layer: 0, color: PlatePalette.lotusViolet, arcThickness: 34),
      const PlateSpec(id: 'e42_mid', shape: PlateShapeType.ring, center: Offset.zero, size: Size(176, 176), layer: 1, color: PlatePalette.lotusPink, arcThickness: 32),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'e42_drop_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 62, math.sin(a) * 62),
          size: const Size(52, 96),
          initialAngle: a + math.pi / 2,
          layer: 2 + i,
          color: i.isEven ? PlatePalette.skyBlue : PlatePalette.lotusPink,
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'e42_hex', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(122, 118), layer: 8, color: PlatePalette.lavender),
      PlateSpec(id: 'e42_fl', shape: PlateShapeType.flower, center: Offset.zero, size: Size(96, 96), layer: 9, color: PlatePalette.skyBlue),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 42,
      name: 'Pastel Rangoli',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 118,
      seed: 4217,
    );
  }

  /// Level 43: Design 8 (Left) — Red Suspension Bridge Landmark!
  static LevelDefinition _e43SuspensionBridge() {
    const plates = [
      PlateSpec(id: 'e43_foot_l', shape: PlateShapeType.roundedRect, center: Offset(-56, 116), size: Size(76, 36), layer: 0, color: PlatePalette.teal),
      PlateSpec(id: 'e43_foot_r', shape: PlateShapeType.roundedRect, center: Offset(56, 116), size: Size(76, 36), layer: 1, color: PlatePalette.teal),
      PlateSpec(id: 'e43_pier', shape: PlateShapeType.arc, center: Offset(0, 96), size: Size(146, 140), layer: 2, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.96, sweepAngle: math.pi * 0.92, arcThickness: 34),
      PlateSpec(id: 'e43_col_l', shape: PlateShapeType.pillBar, center: Offset(-50, -24), size: Size(36, 184), layer: 3, color: PlatePalette.coral),
      PlateSpec(id: 'e43_col_r', shape: PlateShapeType.pillBar, center: Offset(50, -24), size: Size(36, 184), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e43_top_beam', shape: PlateShapeType.pillBar, center: Offset(0, -112), size: Size(148, 32), layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'e43_brace1', shape: PlateShapeType.pillBar, center: Offset(0, -56), size: Size(134, 24), initialAngle: 0.45, layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e43_brace2', shape: PlateShapeType.pillBar, center: Offset(0, -56), size: Size(134, 24), initialAngle: -0.45, layer: 7, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e43_deck', shape: PlateShapeType.roundedRect, center: Offset(0, 22), size: Size(228, 44), initialAngle: -0.14, layer: 8, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e43_rail', shape: PlateShapeType.pillBar, center: Offset(0, 22), size: Size(218, 24), initialAngle: -0.14, layer: 9, color: PlatePalette.skyBlue),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 43,
      name: 'Suspension Bridge',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 120,
      seed: 4318,
    );
  }

  /// Level 44: Design 8 (Right) — Colorful Tilted Leaning Tower!
  static LevelDefinition _e44LeaningTower() {
    const tilt = -0.12;
    const plates = [
      PlateSpec(id: 'e44_base', shape: PlateShapeType.trapezoid, center: Offset(-12, 114), size: Size(166, 48), initialAngle: tilt, layer: 0, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'e44_t1', shape: PlateShapeType.roundedRect, center: Offset(-10, 74), size: Size(154, 42), initialAngle: tilt, layer: 1, color: PlatePalette.coral),
      PlateSpec(id: 'e44_t2', shape: PlateShapeType.roundedRect, center: Offset(-6, 36), size: Size(146, 42), initialAngle: tilt, layer: 2, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e44_t3', shape: PlateShapeType.roundedRect, center: Offset(-2, -2), size: Size(140, 42), initialAngle: tilt, layer: 3, color: PlatePalette.teal),
      PlateSpec(id: 'e44_t4', shape: PlateShapeType.roundedRect, center: Offset(2, -40), size: Size(134, 42), initialAngle: tilt, layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e44_t5', shape: PlateShapeType.roundedRect, center: Offset(6, -78), size: Size(126, 42), initialAngle: tilt, layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'e44_crown', shape: PlateShapeType.roundedRect, center: Offset(10, -114), size: Size(96, 38), initialAngle: tilt, layer: 6, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e44_spine_l', shape: PlateShapeType.pillBar, center: Offset(-38, 0), size: Size(26, 224), initialAngle: tilt, layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e44_spine_r', shape: PlateShapeType.pillBar, center: Offset(38, 0), size: Size(26, 224), initialAngle: tilt, layer: 8, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e44_arch', shape: PlateShapeType.cross, center: Offset(0, 6), size: Size(126, 126), initialAngle: tilt, layer: 9, color: PlatePalette.softPink),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 44,
      name: 'Leaning Tower',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 122,
      seed: 4419,
    );
  }

  /// Level 45: EXPERT MID-BOSS — Monumental Grand Diwali Diya!
  static LevelDefinition _e45GrandDiyaBoss() {
    const plates = [
      PlateSpec(id: 'e45_halo', shape: PlateShapeType.ring, center: Offset(0, -64), size: Size(156, 156), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 26),
      PlateSpec(id: 'e45_base', shape: PlateShapeType.arc, center: Offset(0, 62), size: Size(216, 134), layer: 1, color: PlatePalette.warmYellow, startAngle: math.pi * 0.05, sweepAngle: math.pi * 0.90, arcThickness: 32),
      PlateSpec(id: 'e45_sl', shape: PlateShapeType.arc, center: Offset(-90, 34), size: Size(102, 114), layer: 2, color: PlatePalette.lavender, startAngle: math.pi * 0.42, sweepAngle: math.pi * 1.18, arcThickness: 28),
      PlateSpec(id: 'e45_sr', shape: PlateShapeType.arc, center: Offset(90, 34), size: Size(102, 114), layer: 3, color: PlatePalette.lavender, startAngle: -math.pi * 0.60, sweepAngle: math.pi * 1.18, arcThickness: 28),
      PlateSpec(id: 'e45_bowl', shape: PlateShapeType.trapezoid, center: Offset(0, 44), size: Size(202, 98), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e45_rim', shape: PlateShapeType.pillBar, center: Offset(0, 2), size: Size(214, 28), layer: 5, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e45_band', shape: PlateShapeType.pillBar, center: Offset(0, 78), size: Size(184, 28), layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'e45_p1', shape: PlateShapeType.petal, center: Offset(-54, 42), size: Size(44, 78), initialAngle: -0.45, layer: 7, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e45_p2', shape: PlateShapeType.petal, center: Offset(54, 42), size: Size(44, 78), initialAngle: 0.45, layer: 8, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e45_flower', shape: PlateShapeType.flower, center: Offset(0, 44), size: Size(94, 94), layer: 9, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e45_flame1', shape: PlateShapeType.petal, center: Offset(0, -76), size: Size(84, 144), layer: 10, color: PlatePalette.coral),
      PlateSpec(id: 'e45_flame2', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(52, 102), layer: 11, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 45,
      name: 'Grand Diya',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 145,
      seed: 4520,
      isBoss: true,
      mechanicHint: 'Expert Mid-Boss — Dismantle the glowing Festive Diya!',
    );
  }

  /// Level 46: Design 1 Variant — Dense 8-Arc Celtic Wood Weave!
  static LevelDefinition _e46CelticWoodWeave() {
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e46_base', shape: PlateShapeType.circle, center: Offset.zero, size: Size(224, 224), layer: 0, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      const PlateSpec(id: 'e46_cross', shape: PlateShapeType.cross, center: Offset.zero, size: Size(214, 214), layer: 1, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      plates.add(
        PlateSpec(
          id: 'e46_arc_$i',
          shape: PlateShapeType.arc,
          center: Offset(math.cos(a) * 32, math.sin(a) * 32),
          size: const Size(168, 168),
          layer: 2 + i,
          color: i.isEven ? PlatePalette.woodLight : PlatePalette.woodOak,
          material: PlateMaterial.woodPlank,
          startAngle: a + 0.3,
          sweepAngle: math.pi * 0.72,
          arcThickness: 26,
        ),
      );
    }
    plates.add(const PlateSpec(id: 'e46_core', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(106, 106), layer: 10, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank));
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 46,
      name: 'Celtic Wood Weave',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 125,
      seed: 4621,
    );
  }

  /// Level 47: Design 4 Variant — Lotus Sanctuary over Turquoise Ring & Wood Pedestal.
  static LevelDefinition _e47LotusSanctuary() {
    const plates = [
      PlateSpec(id: 'e47_ring', shape: PlateShapeType.ring, center: Offset(0, -6), size: Size(228, 228), layer: 0, color: PlatePalette.teal, arcThickness: 28),
      PlateSpec(id: 'e47_ped', shape: PlateShapeType.trapezoid, center: Offset(0, 96), size: Size(146, 56), initialAngle: math.pi, layer: 1, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'e47_ll', shape: PlateShapeType.petal, center: Offset(-68, 74), size: Size(54, 102), initialAngle: -2.15, layer: 2, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e47_lr', shape: PlateShapeType.petal, center: Offset(68, 74), size: Size(54, 102), initialAngle: 2.15, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e47_ol', shape: PlateShapeType.petal, center: Offset(-78, 16), size: Size(56, 126), initialAngle: -1.32, layer: 4, color: PlatePalette.lotusViolet),
      PlateSpec(id: 'e47_or', shape: PlateShapeType.petal, center: Offset(78, 16), size: Size(56, 126), initialAngle: 1.32, layer: 5, color: PlatePalette.lotusViolet),
      PlateSpec(id: 'e47_ml', shape: PlateShapeType.petal, center: Offset(-64, -34), size: Size(56, 124), initialAngle: -0.82, layer: 6, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e47_mr', shape: PlateShapeType.petal, center: Offset(64, -34), size: Size(56, 124), initialAngle: 0.82, layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e47_top', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(68, 132), layer: 8, color: PlatePalette.coral),
      PlateSpec(id: 'e47_bot', shape: PlateShapeType.petal, center: Offset(0, 52), size: Size(62, 114), initialAngle: math.pi, layer: 9, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e47_core', shape: PlateShapeType.flower, center: Offset(0, -6), size: Size(108, 108), layer: 10, color: PlatePalette.lotusPink),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 47,
      name: 'Lotus Sanctuary',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 128,
      seed: 4722,
    );
  }

  /// Level 48: Design 7 Variant — Oversized 7-Blossom Royal Bouquet!
  static LevelDefinition _e48RoyalBouquet() {
    const plates = [
      PlateSpec(id: 'e48_ll', shape: PlateShapeType.petal, center: Offset(-88, -14), size: Size(60, 122), initialAngle: -0.68, layer: 0, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e48_lr', shape: PlateShapeType.petal, center: Offset(88, -14), size: Size(60, 122), initialAngle: 0.68, layer: 1, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e48_cone', shape: PlateShapeType.trapezoid, center: Offset(0, 50), size: Size(184, 136), layer: 2, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e48_rib', shape: PlateShapeType.roundedRect, center: Offset(0, 114), size: Size(76, 66), layer: 3, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e48_f1', shape: PlateShapeType.flower, center: Offset(0, -96), size: Size(88, 88), layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e48_f2', shape: PlateShapeType.flower, center: Offset(-56, -74), size: Size(88, 88), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'e48_f3', shape: PlateShapeType.flower, center: Offset(56, -74), size: Size(88, 88), layer: 6, color: PlatePalette.lavender),
      PlateSpec(id: 'e48_f4', shape: PlateShapeType.flower, center: Offset(-68, -22), size: Size(90, 90), layer: 7, color: PlatePalette.lotusViolet),
      PlateSpec(id: 'e48_f5', shape: PlateShapeType.flower, center: Offset(68, -22), size: Size(90, 90), layer: 8, color: PlatePalette.coral),
      PlateSpec(id: 'e48_f6', shape: PlateShapeType.flower, center: Offset(0, -34), size: Size(96, 96), layer: 9, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e48_bow', shape: PlateShapeType.pillBar, center: Offset(0, 72), size: Size(134, 28), initialAngle: -0.18, layer: 10, color: PlatePalette.lotusPink),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 48,
      name: 'Royal Bouquet',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 130,
      seed: 4823,
    );
  }

  /// Level 49: Design 2 × Design 3 Fusion — Rangoli Lantern!
  static LevelDefinition _e49RangoliLantern() {
    const plates = [
      PlateSpec(id: 'e49_ring', shape: PlateShapeType.ring, center: Offset(0, 14), size: Size(224, 224), layer: 0, color: PlatePalette.lavender, arcThickness: 32),
      PlateSpec(id: 'e49_p1', shape: PlateShapeType.petal, center: Offset(-74, 14), size: Size(52, 98), initialAngle: -math.pi / 2, layer: 1, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e49_p2', shape: PlateShapeType.petal, center: Offset(74, 14), size: Size(52, 98), initialAngle: math.pi / 2, layer: 2, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e49_p3', shape: PlateShapeType.petal, center: Offset(-54, 68), size: Size(52, 96), initialAngle: -2.35, layer: 3, color: PlatePalette.teal),
      PlateSpec(id: 'e49_p4', shape: PlateShapeType.petal, center: Offset(54, 68), size: Size(52, 96), initialAngle: 2.35, layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'e49_bowl', shape: PlateShapeType.trapezoid, center: Offset(0, 62), size: Size(176, 86), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'e49_rim', shape: PlateShapeType.pillBar, center: Offset(0, 18), size: Size(192, 28), layer: 6, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e49_cross', shape: PlateShapeType.cross, center: Offset(0, 14), size: Size(156, 156), layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e49_flower', shape: PlateShapeType.flower, center: Offset(0, 52), size: Size(92, 92), layer: 8, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e49_flame1', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(82, 142), layer: 9, color: PlatePalette.coral),
      PlateSpec(id: 'e49_flame2', shape: PlateShapeType.petal, center: Offset(0, -60), size: Size(50, 96), layer: 10, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 49,
      name: 'Rangoli Lantern',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 132,
      seed: 4924,
    );
  }

  /// Level 50: Design 8 (Left) Variant — Grand Double-Deck Suspension Bridge Vault!
  static LevelDefinition _e50GrandBridgeVault() {
    const plates = [
      PlateSpec(id: 'e50_fl', shape: PlateShapeType.roundedRect, center: Offset(-64, 118), size: Size(80, 34), layer: 0, color: PlatePalette.teal),
      PlateSpec(id: 'e50_fr', shape: PlateShapeType.roundedRect, center: Offset(64, 118), size: Size(80, 34), layer: 1, color: PlatePalette.teal),
      PlateSpec(id: 'e50_arch', shape: PlateShapeType.arc, center: Offset(0, 100), size: Size(162, 144), layer: 2, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.96, sweepAngle: math.pi * 0.92, arcThickness: 32),
      PlateSpec(id: 'e50_tl', shape: PlateShapeType.pillBar, center: Offset(-56, -24), size: Size(34, 194), layer: 3, color: PlatePalette.coral),
      PlateSpec(id: 'e50_tr', shape: PlateShapeType.pillBar, center: Offset(56, -24), size: Size(34, 194), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'e50_top', shape: PlateShapeType.pillBar, center: Offset(0, -116), size: Size(166, 30), layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'e50_cab_l', shape: PlateShapeType.pillBar, center: Offset(-90, -24), size: Size(24, 168), initialAngle: 0.36, layer: 6, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'e50_cab_r', shape: PlateShapeType.pillBar, center: Offset(90, -24), size: Size(24, 168), initialAngle: -0.36, layer: 7, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'e50_x1', shape: PlateShapeType.pillBar, center: Offset(0, -60), size: Size(146, 24), initialAngle: 0.44, layer: 8, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e50_x2', shape: PlateShapeType.pillBar, center: Offset(0, -60), size: Size(146, 24), initialAngle: -0.44, layer: 9, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'e50_deck1', shape: PlateShapeType.roundedRect, center: Offset(0, 10), size: Size(234, 38), initialAngle: -0.14, layer: 10, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e50_deck2', shape: PlateShapeType.pillBar, center: Offset(0, 44), size: Size(220, 26), initialAngle: -0.14, layer: 11, color: PlatePalette.skyBlue),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 50,
      name: 'Grand Bridge Vault',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 135,
      seed: 5025,
    );
  }

  /// Level 51: Design 6 × Design 7 Fusion — Floral Portrait Crest!
  static LevelDefinition _e51FloralPortrait() {
    const plates = [
      PlateSpec(id: 'e51_tail', shape: PlateShapeType.roundedRect, center: Offset(78, 2), size: Size(62, 114), initialAngle: -0.22, layer: 0, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e51_dress', shape: PlateShapeType.trapezoid, center: Offset(10, 76), size: Size(164, 122), initialAngle: math.pi, layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'e51_face', shape: PlateShapeType.circle, center: Offset(-10, -24), size: Size(148, 148), layer: 2, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'e51_turban1', shape: PlateShapeType.arc, center: Offset(8, -58), size: Size(172, 144), layer: 3, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.86, arcThickness: 34),
      PlateSpec(id: 'e51_turban2', shape: PlateShapeType.pillBar, center: Offset(-2, -78), size: Size(188, 40), initialAngle: 0.40, layer: 4, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e51_turban3', shape: PlateShapeType.pillBar, center: Offset(-8, -56), size: Size(182, 34), initialAngle: 0.44, layer: 5, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e51_ear', shape: PlateShapeType.ring, center: Offset(42, 4), size: Size(56, 56), layer: 6, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 18),
      PlateSpec(id: 'e51_sleeve', shape: PlateShapeType.pillBar, center: Offset(16, 72), size: Size(120, 44), initialAngle: -0.78, layer: 7, color: PlatePalette.teal),
      PlateSpec(id: 'e51_fl1', shape: PlateShapeType.flower, center: Offset(-74, 42), size: Size(88, 88), layer: 8, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e51_fl2', shape: PlateShapeType.flower, center: Offset(-54, 84), size: Size(92, 92), layer: 9, color: PlatePalette.coral),
      PlateSpec(id: 'e51_crown_fl', shape: PlateShapeType.flower, center: Offset(-54, -92), size: Size(82, 82), layer: 10, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 51,
      name: 'Floral Portrait',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 138,
      seed: 5126,
    );
  }

  /// Level 52: Design 3 Variant — Full 12-Layer Prism Rangoli Wheel!
  static LevelDefinition _e52PrismRangoli() {
    final palette = [
      PlatePalette.lotusPink,
      PlatePalette.warmYellow,
      PlatePalette.teal,
      PlatePalette.coral,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.mintGreen,
      PlatePalette.warmYellow,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e52_outer', shape: PlateShapeType.ring, center: Offset.zero, size: Size(240, 240), layer: 0, color: PlatePalette.lotusViolet, arcThickness: 32),
      const PlateSpec(id: 'e52_gold', shape: PlateShapeType.ring, center: Offset.zero, size: Size(188, 188), layer: 1, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 28),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      plates.add(
        PlateSpec(
          id: 'e52_p_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 68, math.sin(a) * 68),
          size: const Size(50, 100),
          initialAngle: a + math.pi / 2,
          layer: 2 + i,
          color: palette[i],
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'e52_ring', shape: PlateShapeType.ring, center: Offset.zero, size: Size(142, 142), layer: 10, color: PlatePalette.lavender, arcThickness: 26),
      PlateSpec(id: 'e52_core', shape: PlateShapeType.flower, center: Offset.zero, size: Size(98, 98), layer: 11, color: PlatePalette.lotusPink),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 52,
      name: 'Prism Rangoli',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 140,
      seed: 5227,
    );
  }

  /// Level 53: Design 8 (Right) Variant — 7-Tier Tilted Bell Tower!
  static LevelDefinition _e53TiltedBellTower() {
    const tilt = -0.14;
    const plates = [
      PlateSpec(id: 'e53_base', shape: PlateShapeType.trapezoid, center: Offset(-16, 118), size: Size(174, 44), initialAngle: tilt, layer: 0, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'e53_t1', shape: PlateShapeType.roundedRect, center: Offset(-12, 82), size: Size(160, 38), initialAngle: tilt, layer: 1, color: PlatePalette.coral),
      PlateSpec(id: 'e53_t2', shape: PlateShapeType.roundedRect, center: Offset(-8, 46), size: Size(152, 38), initialAngle: tilt, layer: 2, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e53_t3', shape: PlateShapeType.roundedRect, center: Offset(-4, 10), size: Size(146, 38), initialAngle: tilt, layer: 3, color: PlatePalette.teal),
      PlateSpec(id: 'e53_t4', shape: PlateShapeType.roundedRect, center: Offset(0, -26), size: Size(140, 38), initialAngle: tilt, layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'e53_t5', shape: PlateShapeType.roundedRect, center: Offset(4, -62), size: Size(134, 38), initialAngle: tilt, layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'e53_t6', shape: PlateShapeType.roundedRect, center: Offset(8, -96), size: Size(124, 36), initialAngle: tilt, layer: 6, color: PlatePalette.lavender),
      PlateSpec(id: 'e53_dome', shape: PlateShapeType.arc, center: Offset(12, -112), size: Size(102, 76), initialAngle: tilt, layer: 7, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, startAngle: -math.pi * 0.95, sweepAngle: math.pi * 0.90, arcThickness: 28),
      PlateSpec(id: 'e53_sl', shape: PlateShapeType.pillBar, center: Offset(-44, 6), size: Size(24, 224), initialAngle: tilt, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'e53_sr', shape: PlateShapeType.pillBar, center: Offset(44, -4), size: Size(24, 224), initialAngle: tilt, layer: 9, color: PlatePalette.mintGreen),
      PlateSpec(id: 'e53_x1', shape: PlateShapeType.pillBar, center: Offset(-2, 10), size: Size(168, 24), initialAngle: 0.62, layer: 10, color: PlatePalette.softPink),
      PlateSpec(id: 'e53_x2', shape: PlateShapeType.pillBar, center: Offset(-2, 10), size: Size(168, 24), initialAngle: -0.62, layer: 11, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 53,
      name: 'Tilted Bell Tower',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 142,
      seed: 5328,
    );
  }

  /// Level 54: Design 1 × Design 5 Fusion — Curved Walnut Arcs over Scalloped Pastel Rangoli!
  static LevelDefinition _e54WalnutRangoliKnot() {
    final plates = <PlateSpec>[
      const PlateSpec(id: 'e54_r1', shape: PlateShapeType.ring, center: Offset.zero, size: Size(236, 236), layer: 0, color: PlatePalette.lotusViolet, arcThickness: 32),
      const PlateSpec(id: 'e54_r2', shape: PlateShapeType.ring, center: Offset.zero, size: Size(176, 176), layer: 1, color: PlatePalette.lotusPink, arcThickness: 30),
      const PlateSpec(id: 'e54_fl', shape: PlateShapeType.flower, center: Offset.zero, size: Size(134, 134), layer: 2, color: PlatePalette.skyBlue),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'e54_warc_$i',
          shape: PlateShapeType.arc,
          center: Offset(math.cos(a) * 34, math.sin(a) * 34),
          size: const Size(168, 168),
          layer: 3 + i,
          color: i.isEven ? PlatePalette.woodLight : PlatePalette.woodWalnut,
          material: PlateMaterial.woodPlank,
          startAngle: a + 0.35,
          sweepAngle: math.pi * 0.78,
          arcThickness: 26,
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'e54_cross', shape: PlateShapeType.cross, center: Offset.zero, size: Size(164, 164), layer: 9, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'e54_core', shape: PlateShapeType.flower, center: Offset.zero, size: Size(96, 96), layer: 10, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 54,
      name: 'Walnut Rangoli Knot',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 145,
      seed: 5429,
    );
  }

  /// Level 55: EXPERT TIER FINALE BOSS — Monument Crest blending Bridge, Rangoli, Wood & Flower!
  static LevelDefinition _e55MonumentCrestBoss() {
    const plates = [
      PlateSpec(id: 'e55_outer', shape: PlateShapeType.ring, center: Offset.zero, size: Size(242, 242), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 30),
      PlateSpec(id: 'e55_arch', shape: PlateShapeType.arc, center: Offset(0, 72), size: Size(188, 144), layer: 1, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank, startAngle: -math.pi * 0.94, sweepAngle: math.pi * 0.88, arcThickness: 30),
      PlateSpec(id: 'e55_tl', shape: PlateShapeType.pillBar, center: Offset(-60, -14), size: Size(32, 188), layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'e55_tr', shape: PlateShapeType.pillBar, center: Offset(60, -14), size: Size(32, 188), layer: 3, color: PlatePalette.coral),
      PlateSpec(id: 'e55_p1', shape: PlateShapeType.petal, center: Offset(0, -78), size: Size(62, 112), layer: 4, color: PlatePalette.lotusPink),
      PlateSpec(id: 'e55_p2', shape: PlateShapeType.petal, center: Offset(-74, -22), size: Size(52, 98), initialAngle: -1.1, layer: 5, color: PlatePalette.teal),
      PlateSpec(id: 'e55_p3', shape: PlateShapeType.petal, center: Offset(74, -22), size: Size(52, 98), initialAngle: 1.1, layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'e55_deck', shape: PlateShapeType.pillBar, center: Offset(0, 26), size: Size(222, 32), layer: 7, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'e55_w1', shape: PlateShapeType.arc, center: Offset(-22, -4), size: Size(158, 158), layer: 8, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank, startAngle: math.pi * 0.55, sweepAngle: math.pi * 0.95, arcThickness: 26),
      PlateSpec(id: 'e55_w2', shape: PlateShapeType.arc, center: Offset(22, -4), size: Size(158, 158), layer: 9, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank, startAngle: -math.pi * 0.45, sweepAngle: math.pi * 0.95, arcThickness: 26),
      PlateSpec(id: 'e55_hex', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(124, 120), layer: 10, color: PlatePalette.lavender),
      PlateSpec(id: 'e55_flower', shape: PlateShapeType.flower, center: Offset.zero, size: Size(98, 98), layer: 11, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 55,
      name: 'Monument Crest',
      tier: LevelTier.expert,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 165,
      seed: 5530,
      isBoss: true,
      mechanicHint: 'Expert Finale Boss — Clear to unlock Festive Wood Theme & Master Tier!',
    );
  }
}
