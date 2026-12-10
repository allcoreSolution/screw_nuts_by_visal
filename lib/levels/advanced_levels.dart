import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'level_builder_helpers.dart';

/// 15 handcrafted artistic Advanced-tier levels (Levels 21-35).
/// Showcases full-density realizations of all 7 artistic designs:
/// Wooden Pinwheel IQ, Imperial Jewel Medallion, Rainbow Dreamcatcher,
/// Endless Lotus Mandala, Frosted Glass Smash Vault, Nursery Crib, and Sunburst Bottle.
class AdvancedLevels {
  AdvancedLevels._();

  static bool handles(int levelNumber) => levelNumber >= 21 && levelNumber <= 35;

  static LevelDefinition generate(int levelNumber) {
    switch (levelNumber) {
      case 21:
        return _a21WoodenIqWheel();
      case 22:
        return _a22ImperialMedallion();
      case 23:
        return _a23RainbowDreamcatcher();
      case 24:
        return _a24EndlessMandala();
      case 25:
        return _a25GlassSmashVault();
      case 26:
        return _a26NurseryCrib();
      case 27:
        return _a27SunburstBottle();
      case 28:
        return _a28WalnutFortress();
      case 29:
        return _a29SapphireAmulet();
      case 30:
        return _a30MysticDreamcatcher();
      case 31:
        return _a31RoyalLotusBloom();
      case 32:
        return _a32ShatterGrid();
      case 33:
        return _a33StarlightNursery();
      case 34:
        return _a34WoodGlassVault();
      case 35:
        return _a35PalaceCrestBoss();
      default:
        return _a21WoodenIqWheel();
    }
  }

  /// Level 21: Full Design 1 — Wooden Pinwheel + Nested Square & Rotated Diamond Frame!
  static LevelDefinition _a21WoodenIqWheel() {
    final shades = [
      PlatePalette.woodWalnut,
      PlatePalette.woodOak,
      PlatePalette.woodLight,
      PlatePalette.woodOak,
      PlatePalette.woodWalnut,
      PlatePalette.woodLight,
    ];
    final plates = <PlateSpec>[];
    for (int i = 0; i < 6; i++) {
      plates.add(
        PlateSpec(
          id: 'a21_plank_$i',
          shape: PlateShapeType.pillBar,
          center: Offset.zero,
          size: const Size(234, 30),
          initialAngle: i * math.pi / 6,
          layer: i,
          color: shades[i],
          material: PlateMaterial.woodPlank,
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'a21_sq_t', shape: PlateShapeType.pillBar, center: Offset(0, -64), size: Size(158, 28), layer: 6, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a21_sq_b', shape: PlateShapeType.pillBar, center: Offset(0, 64), size: Size(158, 28), layer: 7, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a21_sq_l', shape: PlateShapeType.pillBar, center: Offset(-64, 0), size: Size(28, 158), layer: 8, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a21_sq_r', shape: PlateShapeType.pillBar, center: Offset(64, 0), size: Size(28, 158), layer: 9, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a21_inner_dia', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(118, 118), layer: 10, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 21,
      name: 'Wooden IQ Wheel',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 8,
      colorCount: 6,
      rewardCoins: 85,
      seed: 2101,
    );
  }

  /// Level 22: Full Design 4 — Royal Gold & Cobalt Jewel Medallion with Clasp & Ruby Core!
  static LevelDefinition _a22ImperialMedallion() {
    const plates = [
      PlateSpec(id: 'a22_clasp', shape: PlateShapeType.circle, center: Offset(0, -118), size: Size(70, 70), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'a22_gold1', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(232, 232), layer: 1, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 32),
      PlateSpec(id: 'a22_blue1', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(194, 194), layer: 2, color: PlatePalette.royalCobalt, arcThickness: 32),
      PlateSpec(id: 'a22_gold2', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(152, 152), layer: 3, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 28),
      PlateSpec(id: 'a22_blue2', shape: PlateShapeType.ring, center: Offset(0, 18), size: Size(118, 118), layer: 4, color: PlatePalette.royalCobalt, arcThickness: 26),
      PlateSpec(id: 'a22_em_t', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(56, 56), initialAngle: math.pi / 2, layer: 5, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a22_em_b', shape: PlateShapeType.petal, center: Offset(0, 104), size: Size(56, 56), initialAngle: math.pi / 2, layer: 6, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a22_em_l', shape: PlateShapeType.petal, center: Offset(-84, 18), size: Size(48, 70), layer: 7, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a22_em_r', shape: PlateShapeType.petal, center: Offset(84, 18), size: Size(48, 70), layer: 8, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a22_ruby', shape: PlateShapeType.petal, center: Offset(0, 18), size: Size(68, 92), layer: 9, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 22,
      name: 'Imperial Medallion',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 8,
      colorCount: 6,
      rewardCoins: 88,
      seed: 2202,
    );
  }

  /// Level 23: Full Design 5 — Rainbow Dreamcatcher with Violet Hoop, Web & 3 Feathers!
  static LevelDefinition _a23RainbowDreamcatcher() {
    const plates = [
      PlateSpec(id: 'a23_hoop', shape: PlateShapeType.ring, center: Offset(0, -24), size: Size(212, 212), layer: 0, color: PlatePalette.lavender, arcThickness: 30),
      PlateSpec(id: 'a23_fl', shape: PlateShapeType.petal, center: Offset(-70, 108), size: Size(48, 88), initialAngle: 0.22, layer: 1, color: PlatePalette.coral),
      PlateSpec(id: 'a23_fc', shape: PlateShapeType.petal, center: Offset(0, 114), size: Size(52, 92), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a23_fr', shape: PlateShapeType.petal, center: Offset(70, 108), size: Size(48, 88), initialAngle: -0.22, layer: 3, color: PlatePalette.teal),
      PlateSpec(id: 'a23_w1', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(176, 176), layer: 4, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.9, sweepAngle: math.pi * 0.85, arcThickness: 28),
      PlateSpec(id: 'a23_w2', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(176, 176), layer: 5, color: PlatePalette.mintGreen, startAngle: math.pi * 0.1, sweepAngle: math.pi * 0.85, arcThickness: 28),
      PlateSpec(id: 'a23_w3', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(134, 134), layer: 6, color: PlatePalette.coral, startAngle: -math.pi * 0.35, sweepAngle: math.pi * 0.95, arcThickness: 26),
      PlateSpec(id: 'a23_w4', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(134, 134), layer: 7, color: PlatePalette.warmYellow, startAngle: math.pi * 0.65, sweepAngle: math.pi * 0.95, arcThickness: 26),
      PlateSpec(id: 'a23_s1', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(182, 26), initialAngle: 0.45, layer: 8, color: PlatePalette.softPink),
      PlateSpec(id: 'a23_s2', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(182, 26), initialAngle: -0.45, layer: 9, color: PlatePalette.teal),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 23,
      name: 'Rainbow Dreamcatcher',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 8,
      colorCount: 6,
      rewardCoins: 90,
      seed: 2303,
    );
  }

  /// Level 24: Full Design 2 — 3-Ring Scalloped Pastel Lotus Mandala!
  static LevelDefinition _a24EndlessMandala() {
    final colors = [
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'a24_outer', shape: PlateShapeType.ring, center: Offset.zero, size: Size(236, 236), layer: 0, color: PlatePalette.lotusViolet, arcThickness: 34),
      const PlateSpec(id: 'a24_mid', shape: PlateShapeType.ring, center: Offset.zero, size: Size(170, 170), layer: 1, color: PlatePalette.lotusPink, arcThickness: 32),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      plates.add(
        PlateSpec(
          id: 'a24_petal_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 62, math.sin(a) * 62),
          size: const Size(52, 98),
          initialAngle: a + math.pi / 2,
          layer: 2 + i,
          color: colors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'a24_core', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(106, 102), layer: 10, color: PlatePalette.skyBlue));
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 24,
      name: 'Endless Mandala',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 92,
      seed: 2404,
    );
  }

  /// Level 25: Full Design 6 — Heavy Frosted Square Glass Vault Mosaic (Smash It!).
  static LevelDefinition _a25GlassSmashVault() {
    const plates = [
      PlateSpec(id: 'a25_back', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(228, 228), layer: 0, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a25_b1', shape: PlateShapeType.pillBar, center: Offset(-56, -56), size: Size(146, 30), initialAngle: -0.78, layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a25_b2', shape: PlateShapeType.pillBar, center: Offset(56, 56), size: Size(146, 30), initialAngle: -0.78, layer: 2, color: PlatePalette.lavender),
      PlateSpec(id: 'a25_b3', shape: PlateShapeType.pillBar, center: Offset(56, -56), size: Size(146, 30), initialAngle: 0.78, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a25_b4', shape: PlateShapeType.pillBar, center: Offset(-56, 56), size: Size(146, 30), initialAngle: 0.78, layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'a25_h', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(206, 32), layer: 5, color: PlatePalette.softPink),
      PlateSpec(id: 'a25_v', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(32, 206), layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a25_pane_l', shape: PlateShapeType.roundedRect, center: Offset(-48, 0), size: Size(96, 188), layer: 7, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a25_pane_r', shape: PlateShapeType.roundedRect, center: Offset(48, 0), size: Size(96, 188), layer: 8, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a25_glass_top', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(164, 164), layer: 9, color: PlatePalette.lavender),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 25,
      name: 'Glass Smash Vault',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 95,
      seed: 2505,
    );
  }

  /// Level 26: Full Design 7 — Nursery Crib with Clouds, Perched Bird & Star Mobile!
  static LevelDefinition _a26NurseryCrib() {
    const plates = [
      PlateSpec(id: 'a26_base', shape: PlateShapeType.roundedRect, center: Offset(0, 96), size: Size(224, 36), layer: 0, color: PlatePalette.softPink),
      PlateSpec(id: 'a26_r1', shape: PlateShapeType.pillBar, center: Offset(-82, 42), size: Size(26, 126), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'a26_r2', shape: PlateShapeType.pillBar, center: Offset(-41, 42), size: Size(26, 126), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a26_r3', shape: PlateShapeType.pillBar, center: Offset(0, 42), size: Size(26, 126), layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a26_r4', shape: PlateShapeType.pillBar, center: Offset(41, 42), size: Size(26, 126), layer: 4, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a26_r5', shape: PlateShapeType.pillBar, center: Offset(82, 42), size: Size(26, 126), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'a26_rail', shape: PlateShapeType.pillBar, center: Offset(0, -14), size: Size(224, 30), layer: 6, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a26_cloud1', shape: PlateShapeType.roundedRect, center: Offset(-66, -78), size: Size(98, 46), layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a26_cloud2', shape: PlateShapeType.roundedRect, center: Offset(-56, -116), size: Size(88, 40), layer: 8, color: PlatePalette.lavender),
      PlateSpec(id: 'a26_arch', shape: PlateShapeType.arc, center: Offset(42, -52), size: Size(128, 128), layer: 9, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.92, arcThickness: 26),
      PlateSpec(id: 'a26_bird', shape: PlateShapeType.petal, center: Offset(58, -112), size: Size(56, 86), initialAngle: 1.15, layer: 10, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 26,
      name: 'Nursery Crib',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 98,
      seed: 2606,
    );
  }

  /// Level 27: Full Design 3 (Advanced) — Tall Segmented Sunburst Bottle with Anchor & Waves!
  static LevelDefinition _a27SunburstBottle() {
    const plates = [
      PlateSpec(id: 'a27_base', shape: PlateShapeType.pillBar, center: Offset(0, 130), size: Size(188, 28), layer: 0, color: PlatePalette.lavender),
      PlateSpec(id: 'a27_wl', shape: PlateShapeType.pillBar, center: Offset(-80, 38), size: Size(26, 188), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a27_wr', shape: PlateShapeType.pillBar, center: Offset(80, 38), size: Size(26, 188), layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'a27_nl', shape: PlateShapeType.pillBar, center: Offset(-48, -68), size: Size(26, 94), initialAngle: 0.64, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a27_nr', shape: PlateShapeType.pillBar, center: Offset(48, -68), size: Size(26, 94), initialAngle: -0.64, layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a27_collar', shape: PlateShapeType.pillBar, center: Offset(0, -104), size: Size(94, 26), layer: 5, color: PlatePalette.royalCobalt),
      PlateSpec(id: 'a27_cap', shape: PlateShapeType.pillBar, center: Offset(0, -130), size: Size(82, 26), layer: 6, color: PlatePalette.softPink),
      PlateSpec(id: 'a27_wave', shape: PlateShapeType.arc, center: Offset(0, 108), size: Size(146, 84), layer: 7, color: PlatePalette.teal, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.84, arcThickness: 26),
      PlateSpec(id: 'a27_anchor', shape: PlateShapeType.arc, center: Offset(0, 56), size: Size(134, 96), layer: 8, color: PlatePalette.coral, startAngle: math.pi * 0.12, sweepAngle: math.pi * 0.76, arcThickness: 26),
      PlateSpec(id: 'a27_ring', shape: PlateShapeType.ring, center: Offset(0, -6), size: Size(124, 124), layer: 9, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 26),
      PlateSpec(id: 'a27_star', shape: PlateShapeType.cross, center: Offset(0, -6), size: Size(116, 116), initialAngle: 0.4, layer: 10, color: PlatePalette.skyBlue),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 27,
      name: 'Sunburst Bottle',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 100,
      seed: 2707,
    );
  }

  /// Level 28: Design 1 Variant — Walnut & Oak Fortress with Double Diamond Wood Cage.
  static LevelDefinition _a28WalnutFortress() {
    final plates = <PlateSpec>[];
    for (int i = 0; i < 6; i++) {
      plates.add(
        PlateSpec(
          id: 'a28_ray_$i',
          shape: PlateShapeType.pillBar,
          center: Offset.zero,
          size: const Size(236, 28),
          initialAngle: i * math.pi / 6,
          layer: i,
          color: i.isEven ? PlatePalette.woodWalnut : PlatePalette.woodOak,
          material: PlateMaterial.woodPlank,
        ),
      );
    }
    plates.addAll(const [
      PlateSpec(id: 'a28_dia1', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(188, 188), layer: 6, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a28_sq_t', shape: PlateShapeType.pillBar, center: Offset(0, -56), size: Size(164, 28), layer: 7, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a28_sq_b', shape: PlateShapeType.pillBar, center: Offset(0, 56), size: Size(164, 28), layer: 8, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a28_cross', shape: PlateShapeType.cross, center: Offset.zero, size: Size(154, 154), layer: 9, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a28_dia2', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(108, 108), layer: 10, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
    ]);
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 28,
      name: 'Walnut Fortress',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 102,
      seed: 2808,
    );
  }

  /// Level 29: Design 4 Variant — Double-Halo Sapphire & Royal Gold Amulet.
  static LevelDefinition _a29SapphireAmulet() {
    const plates = [
      PlateSpec(id: 'a29_clasp', shape: PlateShapeType.hexagon, center: Offset(0, -118), size: Size(76, 72), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'a29_r1', shape: PlateShapeType.ring, center: Offset(0, 16), size: Size(234, 234), layer: 1, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 32),
      PlateSpec(id: 'a29_r2', shape: PlateShapeType.ring, center: Offset(0, 16), size: Size(192, 192), layer: 2, color: PlatePalette.royalCobalt, arcThickness: 32),
      PlateSpec(id: 'a29_r3', shape: PlateShapeType.ring, center: Offset(0, 16), size: Size(146, 146), layer: 3, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 28),
      PlateSpec(id: 'a29_p1', shape: PlateShapeType.petal, center: Offset(-82, 16), size: Size(48, 72), layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'a29_p2', shape: PlateShapeType.petal, center: Offset(82, 16), size: Size(48, 72), layer: 5, color: PlatePalette.teal),
      PlateSpec(id: 'a29_p3', shape: PlateShapeType.petal, center: Offset(0, -66), size: Size(56, 56), initialAngle: math.pi / 2, layer: 6, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a29_p4', shape: PlateShapeType.petal, center: Offset(0, 98), size: Size(56, 56), initialAngle: math.pi / 2, layer: 7, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a29_cross', shape: PlateShapeType.cross, center: Offset(0, 16), size: Size(156, 156), initialAngle: 0.78, layer: 8, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'a29_ruby', shape: PlateShapeType.diamond, center: Offset(0, 16), size: Size(98, 98), layer: 9, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 29,
      name: 'Sapphire Amulet',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 105,
      seed: 2909,
    );
  }

  /// Level 30: Design 5 Variant — Double-Hoop Mystic Dreamcatcher with Star Web!
  static LevelDefinition _a30MysticDreamcatcher() {
    const plates = [
      PlateSpec(id: 'a30_h1', shape: PlateShapeType.ring, center: Offset(0, -24), size: Size(218, 218), layer: 0, color: PlatePalette.lavender, arcThickness: 28),
      PlateSpec(id: 'a30_h2', shape: PlateShapeType.ring, center: Offset(0, -24), size: Size(162, 162), layer: 1, color: PlatePalette.teal, arcThickness: 26),
      PlateSpec(id: 'a30_fl', shape: PlateShapeType.petal, center: Offset(-74, 108), size: Size(48, 86), initialAngle: 0.24, layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'a30_fc', shape: PlateShapeType.petal, center: Offset(0, 114), size: Size(52, 92), layer: 3, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a30_fr', shape: PlateShapeType.petal, center: Offset(74, 108), size: Size(48, 86), initialAngle: -0.24, layer: 4, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a30_a1', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(192, 192), layer: 5, color: PlatePalette.softPink, startAngle: -math.pi * 0.8, sweepAngle: math.pi * 0.8, arcThickness: 26),
      PlateSpec(id: 'a30_a2', shape: PlateShapeType.arc, center: Offset(0, -24), size: Size(192, 192), layer: 6, color: PlatePalette.mintGreen, startAngle: math.pi * 0.2, sweepAngle: math.pi * 0.8, arcThickness: 26),
      PlateSpec(id: 'a30_b1', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(188, 26), initialAngle: 0, layer: 7, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a30_b2', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(188, 26), initialAngle: math.pi / 3, layer: 8, color: PlatePalette.coral),
      PlateSpec(id: 'a30_b3', shape: PlateShapeType.pillBar, center: Offset(0, -24), size: Size(188, 26), initialAngle: -math.pi / 3, layer: 9, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a30_core', shape: PlateShapeType.hexagon, center: Offset(0, -24), size: Size(92, 88), layer: 10, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 30,
      name: 'Mystic Dreamcatcher',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 108,
      seed: 3010,
    );
  }

  /// Level 31: Design 2 Variant — 8-Petal Royal Lotus Bloom over Layered Rings.
  static LevelDefinition _a31RoyalLotusBloom() {
    final colors = [
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.teal,
      PlatePalette.lotusPink,
      PlatePalette.lotusViolet,
      PlatePalette.skyBlue,
      PlatePalette.teal,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'a31_r1', shape: PlateShapeType.ring, center: Offset.zero, size: Size(238, 238), layer: 0, color: PlatePalette.lotusPink, arcThickness: 32),
      const PlateSpec(id: 'a31_r2', shape: PlateShapeType.ring, center: Offset.zero, size: Size(176, 176), layer: 1, color: PlatePalette.lotusViolet, arcThickness: 30),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      plates.add(
        PlateSpec(
          id: 'a31_p_$i',
          shape: PlateShapeType.petal,
          center: Offset(math.cos(a) * 64, math.sin(a) * 64),
          size: const Size(50, 96),
          initialAngle: a + math.pi / 2,
          layer: 2 + i,
          color: colors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'a31_hex', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(118, 114), layer: 10, color: PlatePalette.skyBlue));
    plates.add(const PlateSpec(id: 'a31_gold', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(92, 92), layer: 11, color: PlatePalette.royalGold, material: PlateMaterial.royalGold));
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 31,
      name: 'Royal Lotus Bloom',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 110,
      seed: 3111,
    );
  }

  /// Level 32: Design 6 Variant — Twin Frosted Glass Panes over Dense Shatter Grid.
  static LevelDefinition _a32ShatterGrid() {
    const plates = [
      PlateSpec(id: 'a32_base', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(232, 232), layer: 0, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a32_h1', shape: PlateShapeType.pillBar, center: Offset(0, -68), size: Size(206, 28), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a32_h2', shape: PlateShapeType.pillBar, center: Offset(0, 68), size: Size(206, 28), layer: 2, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a32_v1', shape: PlateShapeType.pillBar, center: Offset(-68, 0), size: Size(28, 206), layer: 3, color: PlatePalette.lavender),
      PlateSpec(id: 'a32_v2', shape: PlateShapeType.pillBar, center: Offset(68, 0), size: Size(28, 206), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'a32_d1', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(224, 28), initialAngle: 0.78, layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a32_d2', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(224, 28), initialAngle: -0.78, layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'a32_p1', shape: PlateShapeType.roundedRect, center: Offset(-44, -44), size: Size(110, 110), layer: 7, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a32_p2', shape: PlateShapeType.roundedRect, center: Offset(44, 44), size: Size(110, 110), layer: 8, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a32_top', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(168, 168), layer: 9, color: PlatePalette.lavender),
      PlateSpec(id: 'a32_cross', shape: PlateShapeType.cross, center: Offset.zero, size: Size(134, 134), layer: 10, color: PlatePalette.skyBlue),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 32,
      name: 'Shatter Grid',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 112,
      seed: 3212,
    );
  }

  /// Level 33: Design 7 Variant — Starlight Nursery with Expanded Crib & Double Clouds.
  static LevelDefinition _a33StarlightNursery() {
    const plates = [
      PlateSpec(id: 'a33_bed', shape: PlateShapeType.roundedRect, center: Offset(0, 98), size: Size(228, 34), layer: 0, color: PlatePalette.softPink),
      PlateSpec(id: 'a33_r1', shape: PlateShapeType.pillBar, center: Offset(-84, 44), size: Size(26, 126), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'a33_r2', shape: PlateShapeType.pillBar, center: Offset(-42, 44), size: Size(26, 126), layer: 2, color: PlatePalette.warmYellow),
      PlateSpec(id: 'a33_r3', shape: PlateShapeType.pillBar, center: Offset(0, 44), size: Size(26, 126), layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a33_r4', shape: PlateShapeType.pillBar, center: Offset(42, 44), size: Size(26, 126), layer: 4, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a33_r5', shape: PlateShapeType.pillBar, center: Offset(84, 44), size: Size(26, 126), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'a33_rail', shape: PlateShapeType.pillBar, center: Offset(0, -14), size: Size(228, 30), layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'a33_c1', shape: PlateShapeType.roundedRect, center: Offset(-68, -76), size: Size(102, 44), layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a33_c2', shape: PlateShapeType.roundedRect, center: Offset(-52, -118), size: Size(92, 38), layer: 8, color: PlatePalette.lavender),
      PlateSpec(id: 'a33_arc', shape: PlateShapeType.arc, center: Offset(44, -52), size: Size(134, 134), layer: 9, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.92, arcThickness: 26),
      PlateSpec(id: 'a33_star', shape: PlateShapeType.diamond, center: Offset(42, -56), size: Size(86, 86), layer: 10, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
      PlateSpec(id: 'a33_pet', shape: PlateShapeType.hexagon, center: Offset(0, 44), size: Size(108, 100), layer: 11, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 33,
      name: 'Starlight Nursery',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 115,
      seed: 3313,
    );
  }

  /// Level 34: Design 1 × Design 6 Fusion — Wooden Diamond Lattice Sealed Under Frosted Glass.
  static LevelDefinition _a34WoodGlassVault() {
    const plates = [
      PlateSpec(id: 'a34_base', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(234, 234), layer: 0, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a34_w1', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 30), initialAngle: 0, layer: 1, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_w2', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 30), initialAngle: math.pi / 2, layer: 2, color: PlatePalette.woodWalnut, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_w3', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 30), initialAngle: math.pi / 4, layer: 3, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_w4', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 30), initialAngle: -math.pi / 4, layer: 4, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_sq_t', shape: PlateShapeType.pillBar, center: Offset(0, -64), size: Size(164, 28), layer: 5, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_sq_b', shape: PlateShapeType.pillBar, center: Offset(0, 64), size: Size(164, 28), layer: 6, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_sq_l', shape: PlateShapeType.pillBar, center: Offset(-64, 0), size: Size(28, 164), layer: 7, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_sq_r', shape: PlateShapeType.pillBar, center: Offset(64, 0), size: Size(28, 164), layer: 8, color: PlatePalette.woodLight, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a34_glass', shape: PlateShapeType.roundedRect, center: Offset.zero, size: Size(166, 166), layer: 9, color: PlatePalette.frostedWhite),
      PlateSpec(id: 'a34_dia', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(124, 124), layer: 10, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 34,
      name: 'Wood & Glass Vault',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 118,
      seed: 3414,
    );
  }

  /// Level 35: ADVANCED TIER FINALE BOSS — Royal Palace Crest combining Medallion, Lotus & Wood!
  static LevelDefinition _a35PalaceCrestBoss() {
    const plates = [
      PlateSpec(id: 'a35_r1', shape: PlateShapeType.ring, center: Offset.zero, size: Size(238, 238), layer: 0, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 32),
      PlateSpec(id: 'a35_r2', shape: PlateShapeType.ring, center: Offset.zero, size: Size(192, 192), layer: 1, color: PlatePalette.royalCobalt, arcThickness: 30),
      PlateSpec(id: 'a35_w1', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 28), initialAngle: 0.78, layer: 2, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a35_w2', shape: PlateShapeType.pillBar, center: Offset.zero, size: Size(226, 28), initialAngle: -0.78, layer: 3, color: PlatePalette.woodOak, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'a35_p1', shape: PlateShapeType.petal, center: Offset(0, -68), size: Size(54, 96), layer: 4, color: PlatePalette.lotusPink),
      PlateSpec(id: 'a35_p2', shape: PlateShapeType.petal, center: Offset(68, 0), size: Size(54, 96), initialAngle: math.pi / 2, layer: 5, color: PlatePalette.lotusViolet),
      PlateSpec(id: 'a35_p3', shape: PlateShapeType.petal, center: Offset(0, 68), size: Size(54, 96), initialAngle: math.pi, layer: 6, color: PlatePalette.skyBlue),
      PlateSpec(id: 'a35_p4', shape: PlateShapeType.petal, center: Offset(-68, 0), size: Size(54, 96), initialAngle: -math.pi / 2, layer: 7, color: PlatePalette.mintGreen),
      PlateSpec(id: 'a35_gold_inner', shape: PlateShapeType.ring, center: Offset.zero, size: Size(136, 136), layer: 8, color: PlatePalette.royalGold, material: PlateMaterial.royalGold, arcThickness: 26),
      PlateSpec(id: 'a35_cross', shape: PlateShapeType.cross, center: Offset.zero, size: Size(146, 146), layer: 9, color: PlatePalette.coral),
      PlateSpec(id: 'a35_hex', shape: PlateShapeType.hexagon, center: Offset.zero, size: Size(102, 98), layer: 10, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 35,
      name: 'Palace Crest',
      tier: LevelTier.hard,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 140,
      seed: 3515,
      isBoss: true,
      mechanicHint: 'Advanced Finale Boss — Clear to unlock Master Tier!',
    );
  }
}
