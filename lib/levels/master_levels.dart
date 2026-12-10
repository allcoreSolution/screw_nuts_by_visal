import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'level_builder_helpers.dart';

/// 20 handcrafted Master-tier levels (Levels 56-75).
/// Signature art style: Brushed Silver-Steel armor & mosaic plates bolted over
/// Warm Terracotta Carved-Wood Silhouettes (Cute Panda, Palm Island, Fairy Castle,
/// Spider Acrobat, Pirate Ranger, Mythic Warrior + Master Bosses) with Key/Lock chains.
class MasterLevels {
  MasterLevels._();

  static bool handles(int levelNumber) => levelNumber >= 56 && levelNumber <= 75;

  static LevelDefinition generate(int levelNumber) {
    switch (levelNumber) {
      case 56:
        return _m56PandaCub();
      case 57:
        return _m57PalmIsland();
      case 58:
        return _m58FairyCastle();
      case 59:
        return _m59SpiderAcrobat();
      case 60:
        return _m60PirateRanger();
      case 61:
        return _m61MythicWarrior();
      case 62:
        return _m62ArmoredPanda();
      case 63:
        return _m63CoconutOasis();
      case 64:
        return _m64CitadelKeep();
      case 65:
        return _m65WarriorKingBoss();
      case 66:
        return _m66CyberAcrobat();
      case 67:
        return _m67SkyCorsair();
      case 68:
        return _m68PandaMech();
      case 69:
        return _m69StormyPalm();
      case 70:
        return _m70GrandCastle();
      case 71:
        return _m71ShadowHero();
      case 72:
        return _m72CaptainArmory();
      case 73:
        return _m73RoyalSpearman();
      case 74:
        return _m74PalaceBastion();
      case 75:
        return _m75MasterSteelCrownBoss();
      default:
        return _m56PandaCub();
    }
  }

  /// Level 56: Design 1 & 2 — Cute Panda Cub (Brushed Steel bolted on Carved Orange-Wood Panda!).
  static LevelDefinition _m56PandaCub() {
    const plates = [
      // Carved orange-wood panda silhouette backing
      PlateSpec(id: 'm56_w_head', shape: PlateShapeType.circle, center: Offset(0, -34), size: Size(190, 178), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm56_w_body', shape: PlateShapeType.roundedRect, center: Offset(0, 74), size: Size(166, 114), layer: 1, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      // Brushed-steel panda ears, head, face patches, snout, torso, legs & tail
      PlateSpec(id: 'm56_ear_l', shape: PlateShapeType.circle, center: Offset(-74, -104), size: Size(68, 68), layer: 2, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_ear_r', shape: PlateShapeType.circle, center: Offset(74, -104), size: Size(68, 68), layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_head', shape: PlateShapeType.circle, center: Offset(0, -36), size: Size(168, 152), layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_eye_l', shape: PlateShapeType.circle, center: Offset(-42, -32), size: Size(62, 54), initialAngle: -0.22, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_eye_r', shape: PlateShapeType.circle, center: Offset(42, -32), size: Size(62, 54), initialAngle: 0.22, layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_snout', shape: PlateShapeType.triangle, center: Offset(0, -2), size: Size(64, 52), initialAngle: math.pi, layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_chest', shape: PlateShapeType.roundedRect, center: Offset(0, 44), size: Size(118, 46), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_leg_l', shape: PlateShapeType.roundedRect, center: Offset(-34, 96), size: Size(56, 66), layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_leg_r', shape: PlateShapeType.roundedRect, center: Offset(34, 96), size: Size(56, 66), layer: 10, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm56_tail', shape: PlateShapeType.diamond, center: Offset(76, 98), size: Size(58, 56), layer: 11, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 56,
      name: 'Panda Cub',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 120,
      seed: 5601,
      keyLockPairs: 1,
      mechanicHint: 'Master Steel — Unscrew golden Keys to unlock Padlocks!',
    );
  }

  /// Level 57: Design 7 — Tropical Palm Tree on Island (Curved Wood Base + Steel Fronds!).
  static LevelDefinition _m57PalmIsland() {
    const plates = [
      PlateSpec(id: 'm57_w_isl', shape: PlateShapeType.crescent, center: Offset(0, 108), size: Size(216, 96), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm57_w_tr', shape: PlateShapeType.trapezoid, center: Offset(-10, 32), size: Size(92, 136), initialAngle: math.pi + 0.14, layer: 1, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm57_s_isl', shape: PlateShapeType.crescent, center: Offset(-18, 106), size: Size(164, 78), layer: 2, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_s_tr', shape: PlateShapeType.trapezoid, center: Offset(-10, 30), size: Size(72, 120), initialAngle: math.pi + 0.14, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_fr1', shape: PlateShapeType.crescent, center: Offset(-74, -46), size: Size(124, 58), initialAngle: -0.45, layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_fr2', shape: PlateShapeType.crescent, center: Offset(-22, -96), size: Size(134, 62), initialAngle: 0.35, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_fr3', shape: PlateShapeType.crescent, center: Offset(62, -74), size: Size(138, 62), initialAngle: -0.20, layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_fr4', shape: PlateShapeType.crescent, center: Offset(74, -8), size: Size(134, 62), initialAngle: 0.58, layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_fr5', shape: PlateShapeType.crescent, center: Offset(-76, -2), size: Size(106, 52), initialAngle: -0.82, layer: 8, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm57_coco', shape: PlateShapeType.circle, center: Offset(4, -36), size: Size(76, 76), layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 57,
      name: 'Palm Island',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 122,
      seed: 5702,
      keyLockPairs: 1,
    );
  }

  /// Level 58: Design 6 — Fairy-Tale Multi-Tower Castle (Twin Spires + Angular Steel Mosaic!).
  static LevelDefinition _m58FairyCastle() {
    const plates = [
      PlateSpec(id: 'm58_w_keep', shape: PlateShapeType.roundedRect, center: Offset(0, 42), size: Size(176, 174), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm58_tur_l', shape: PlateShapeType.roundedRect, center: Offset(-84, 96), size: Size(56, 76), layer: 1, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_tur_r', shape: PlateShapeType.roundedRect, center: Offset(84, 96), size: Size(56, 76), layer: 2, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_roof_l', shape: PlateShapeType.triangle, center: Offset(-86, 46), size: Size(68, 56), layer: 3, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_roof_r', shape: PlateShapeType.triangle, center: Offset(86, 46), size: Size(68, 56), layer: 4, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_top_l', shape: PlateShapeType.trapezoid, center: Offset(-34, -68), size: Size(58, 72), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_top_r', shape: PlateShapeType.trapezoid, center: Offset(32, -62), size: Size(52, 62), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_spire_l', shape: PlateShapeType.triangle, center: Offset(-34, -120), size: Size(84, 62), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_spire_r', shape: PlateShapeType.triangle, center: Offset(32, -108), size: Size(74, 56), layer: 8, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_band', shape: PlateShapeType.roundedRect, center: Offset(0, -14), size: Size(160, 44), layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_mos1', shape: PlateShapeType.triangle, center: Offset(-22, 36), size: Size(106, 74), initialAngle: 0.35, layer: 10, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm58_mos2', shape: PlateShapeType.triangle, center: Offset(28, 48), size: Size(106, 74), initialAngle: -2.45, layer: 11, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 58,
      name: 'Fairy Castle',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 9,
      colorCount: 6,
      rewardCoins: 125,
      seed: 5803,
      keyLockPairs: 1,
    );
  }

  /// Level 59: Design 3 — Leaping Spider Acrobat Hero Silhouette!
  static LevelDefinition _m59SpiderAcrobat() {
    const plates = [
      PlateSpec(id: 'm59_w_core', shape: PlateShapeType.diamond, center: Offset(0, 6), size: Size(192, 206), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm59_arm_l', shape: PlateShapeType.pillBar, center: Offset(-74, -68), size: Size(118, 36), initialAngle: 0.62, layer: 1, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_arm_r', shape: PlateShapeType.pillBar, center: Offset(72, -56), size: Size(108, 36), initialAngle: -0.58, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_leg_l', shape: PlateShapeType.pillBar, center: Offset(-68, 56), size: Size(124, 42), initialAngle: 0.56, layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_shin_l', shape: PlateShapeType.pillBar, center: Offset(-78, 96), size: Size(92, 34), initialAngle: 1.24, layer: 4, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_leg_r', shape: PlateShapeType.pillBar, center: Offset(64, 52), size: Size(124, 42), initialAngle: -0.45, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_shin_r', shape: PlateShapeType.pillBar, center: Offset(48, 98), size: Size(94, 34), initialAngle: -0.92, layer: 6, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_torso', shape: PlateShapeType.trapezoid, center: Offset(0, 4), size: Size(116, 114), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_chest', shape: PlateShapeType.hexagon, center: Offset(0, -14), size: Size(84, 78), layer: 8, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm59_head', shape: PlateShapeType.petal, center: Offset(10, -82), size: Size(62, 86), initialAngle: 0.16, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 59,
      name: 'Spider Acrobat',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 128,
      seed: 5904,
      keyLockPairs: 1,
    );
  }

  /// Level 60: Design 5 — Pirate Ranger with Wide Hat, Raised Blaster & Boots!
  static LevelDefinition _m60PirateRanger() {
    const plates = [
      PlateSpec(id: 'm60_w_body', shape: PlateShapeType.trapezoid, center: Offset(-6, 10), size: Size(154, 224), initialAngle: math.pi, layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm60_gun', shape: PlateShapeType.pillBar, center: Offset(-74, -76), size: Size(36, 114), initialAngle: -0.10, layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_hat_brim', shape: PlateShapeType.crescent, center: Offset(-4, -104), size: Size(134, 62), initialAngle: math.pi, layer: 2, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_hat_top', shape: PlateShapeType.triangle, center: Offset(-6, -124), size: Size(82, 54), layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_sh_r', shape: PlateShapeType.circle, center: Offset(44, -42), size: Size(68, 68), layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_torso', shape: PlateShapeType.trapezoid, center: Offset(-6, -24), size: Size(112, 84), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_belt', shape: PlateShapeType.pillBar, center: Offset(-8, 18), size: Size(116, 32), initialAngle: -0.26, layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_holster', shape: PlateShapeType.pillBar, center: Offset(64, 48), size: Size(34, 102), initialAngle: -0.46, layer: 7, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_leg_l', shape: PlateShapeType.pillBar, center: Offset(-48, 86), size: Size(42, 126), initialAngle: 0.34, layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm60_leg_r', shape: PlateShapeType.pillBar, center: Offset(18, 86), size: Size(42, 126), initialAngle: -0.06, layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 60,
      name: 'Pirate Ranger',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 130,
      seed: 6005,
      keyLockPairs: 2,
    );
  }

  /// Level 61: Design 4 — Mythic Warrior with Tall Staff, Twin Crown Plumes & Flowing Cape!
  static LevelDefinition _m61MythicWarrior() {
    const plates = [
      PlateSpec(id: 'm61_w_cape', shape: PlateShapeType.trapezoid, center: Offset(12, 42), size: Size(202, 188), initialAngle: math.pi, layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm61_staff', shape: PlateShapeType.pillBar, center: Offset(-102, 6), size: Size(26, 248), initialAngle: -0.04, layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_plume_l', shape: PlateShapeType.crescent, center: Offset(-48, -102), size: Size(116, 62), initialAngle: -0.78, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_plume_r', shape: PlateShapeType.crescent, center: Offset(48, -102), size: Size(116, 62), initialAngle: 0.78, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_cape_r', shape: PlateShapeType.trapezoid, center: Offset(66, 48), size: Size(106, 152), initialAngle: math.pi - 0.18, layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_sh', shape: PlateShapeType.pillBar, center: Offset(0, -34), size: Size(156, 40), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_chest', shape: PlateShapeType.hexagon, center: Offset(0, -6), size: Size(102, 88), layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_tunic_l', shape: PlateShapeType.pillBar, center: Offset(-36, 76), size: Size(44, 118), initialAngle: 0.24, layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_tunic_r', shape: PlateShapeType.pillBar, center: Offset(36, 76), size: Size(44, 118), initialAngle: -0.24, layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_tunic_c', shape: PlateShapeType.diamond, center: Offset(0, 74), size: Size(76, 118), layer: 9, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm61_head', shape: PlateShapeType.petal, center: Offset(0, -76), size: Size(56, 70), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 61,
      name: 'Mythic Warrior',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 10,
      colorCount: 6,
      rewardCoins: 132,
      seed: 6106,
      keyLockPairs: 2,
    );
  }

  /// Level 62: Design 1 Variant — Armored Panda with Crossed Steel Ears & 7 Colors Debut!
  static LevelDefinition _m62ArmoredPanda() {
    const plates = [
      PlateSpec(id: 'm62_w_base', shape: PlateShapeType.circle, center: Offset(0, 4), size: Size(222, 222), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm62_ear_l', shape: PlateShapeType.circle, center: Offset(-78, -96), size: Size(74, 74), layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_ear_r', shape: PlateShapeType.circle, center: Offset(78, -96), size: Size(74, 74), layer: 2, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_head', shape: PlateShapeType.hexagon, center: Offset(0, -24), size: Size(176, 158), layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_brow', shape: PlateShapeType.pillBar, center: Offset(0, -68), size: Size(156, 30), layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_eye_l', shape: PlateShapeType.diamond, center: Offset(-46, -24), size: Size(68, 56), layer: 5, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_eye_r', shape: PlateShapeType.diamond, center: Offset(46, -24), size: Size(68, 56), layer: 6, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_snout', shape: PlateShapeType.circle, center: Offset(0, 10), size: Size(72, 62), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_paw_l', shape: PlateShapeType.roundedRect, center: Offset(-54, 88), size: Size(66, 74), layer: 8, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_paw_r', shape: PlateShapeType.roundedRect, center: Offset(54, 88), size: Size(66, 74), layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm62_shield', shape: PlateShapeType.diamond, center: Offset(0, 66), size: Size(94, 84), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 62,
      name: 'Armored Panda',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 135,
      seed: 6207,
      keyLockPairs: 2,
    );
  }

  /// Level 63: Design 7 Variant — Double-Canopy Steel Palm Grove over Twin Island Arcs!
  static LevelDefinition _m63CoconutOasis() {
    const plates = [
      PlateSpec(id: 'm63_w_isl', shape: PlateShapeType.crescent, center: Offset(0, 110), size: Size(234, 98), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm63_tr_l', shape: PlateShapeType.pillBar, center: Offset(-46, 36), size: Size(36, 138), initialAngle: -0.20, layer: 1, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm63_tr_r', shape: PlateShapeType.pillBar, center: Offset(46, 36), size: Size(36, 138), initialAngle: 0.20, layer: 2, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm63_s_isl', shape: PlateShapeType.crescent, center: Offset(0, 108), size: Size(192, 76), layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_f1', shape: PlateShapeType.crescent, center: Offset(-82, -56), size: Size(118, 54), initialAngle: -0.52, layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_f2', shape: PlateShapeType.crescent, center: Offset(-22, -96), size: Size(128, 58), initialAngle: 0.24, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_f3', shape: PlateShapeType.crescent, center: Offset(38, -96), size: Size(128, 58), initialAngle: -0.24, layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_f4', shape: PlateShapeType.crescent, center: Offset(82, -52), size: Size(118, 54), initialAngle: 0.52, layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_bridge', shape: PlateShapeType.pillBar, center: Offset(0, 26), size: Size(146, 30), layer: 8, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_c1', shape: PlateShapeType.circle, center: Offset(-40, -40), size: Size(68, 68), layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm63_c2', shape: PlateShapeType.circle, center: Offset(40, -40), size: Size(68, 68), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 63,
      name: 'Coconut Oasis',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 10,
      colorCount: 7,
      rewardCoins: 138,
      seed: 6308,
      keyLockPairs: 2,
    );
  }

  /// Level 64: Design 6 Variant — Triple-Spire Steel Citadel Keep!
  static LevelDefinition _m64CitadelKeep() {
    const plates = [
      PlateSpec(id: 'm64_w_wall', shape: PlateShapeType.roundedRect, center: Offset(0, 44), size: Size(204, 174), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm64_sp_l', shape: PlateShapeType.triangle, center: Offset(-74, -84), size: Size(76, 86), layer: 1, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_sp_c', shape: PlateShapeType.triangle, center: Offset(0, -108), size: Size(92, 92), layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_sp_r', shape: PlateShapeType.triangle, center: Offset(74, -84), size: Size(76, 86), layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_tw_l', shape: PlateShapeType.roundedRect, center: Offset(-74, 42), size: Size(56, 152), layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_tw_r', shape: PlateShapeType.roundedRect, center: Offset(74, 42), size: Size(56, 152), layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_top', shape: PlateShapeType.roundedRect, center: Offset(0, -24), size: Size(192, 42), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_d1', shape: PlateShapeType.pillBar, center: Offset(0, 34), size: Size(176, 30), initialAngle: 0.42, layer: 7, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_d2', shape: PlateShapeType.pillBar, center: Offset(0, 34), size: Size(176, 30), initialAngle: -0.42, layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_gate', shape: PlateShapeType.hexagon, center: Offset(0, 74), size: Size(96, 92), layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm64_crest', shape: PlateShapeType.diamond, center: Offset(0, 8), size: Size(86, 86), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 64,
      name: 'Citadel Keep',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 140,
      seed: 6409,
      keyLockPairs: 2,
    );
  }

  /// Level 65: MASTER MID-BOSS — Warrior King (Full Density Design 4 with Staff, Plumes & Cape!).
  static LevelDefinition _m65WarriorKingBoss() {
    const plates = [
      PlateSpec(id: 'm65_w_cape', shape: PlateShapeType.trapezoid, center: Offset(10, 40), size: Size(216, 200), initialAngle: math.pi, layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm65_staff', shape: PlateShapeType.pillBar, center: Offset(-104, 4), size: Size(26, 252), initialAngle: -0.04, layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_pl_l', shape: PlateShapeType.crescent, center: Offset(-50, -104), size: Size(124, 64), initialAngle: -0.78, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_pl_r', shape: PlateShapeType.crescent, center: Offset(50, -104), size: Size(124, 64), initialAngle: 0.78, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_cape_r', shape: PlateShapeType.trapezoid, center: Offset(72, 46), size: Size(110, 158), initialAngle: math.pi - 0.16, layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_sh_l', shape: PlateShapeType.circle, center: Offset(-52, -32), size: Size(68, 60), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_sh_r', shape: PlateShapeType.circle, center: Offset(52, -32), size: Size(68, 60), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_chest', shape: PlateShapeType.hexagon, center: Offset(0, -10), size: Size(106, 92), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_belt', shape: PlateShapeType.pillBar, center: Offset(0, 32), size: Size(124, 30), layer: 8, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_sk_l', shape: PlateShapeType.pillBar, center: Offset(-38, 86), size: Size(44, 114), initialAngle: 0.24, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_sk_r', shape: PlateShapeType.pillBar, center: Offset(38, 86), size: Size(44, 114), initialAngle: -0.24, layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm65_head', shape: PlateShapeType.petal, center: Offset(0, -76), size: Size(56, 72), layer: 11, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 65,
      name: 'Warrior King',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 160,
      seed: 6510,
      keyLockPairs: 2,
      isBoss: true,
      mechanicHint: 'Master Boss — Clear to unlock Steel & Timber Theme!',
    );
  }

  /// Level 66: Design 3 Variant — Cyber Acrobat with Double-Plated Armor Limbs!
  static LevelDefinition _m66CyberAcrobat() {
    const plates = [
      PlateSpec(id: 'm66_w_bg', shape: PlateShapeType.hexagon, center: Offset(0, 4), size: Size(214, 214), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm66_arm_l', shape: PlateShapeType.pillBar, center: Offset(-74, -66), size: Size(122, 34), initialAngle: 0.62, layer: 1, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_arm_r', shape: PlateShapeType.pillBar, center: Offset(74, -66), size: Size(122, 34), initialAngle: -0.62, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_leg_l', shape: PlateShapeType.pillBar, center: Offset(-68, 62), size: Size(128, 38), initialAngle: 0.54, layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_leg_r', shape: PlateShapeType.pillBar, center: Offset(68, 62), size: Size(128, 38), initialAngle: -0.54, layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_torso', shape: PlateShapeType.trapezoid, center: Offset(0, 6), size: Size(126, 118), layer: 5, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_cross', shape: PlateShapeType.cross, center: Offset(0, 4), size: Size(164, 164), initialAngle: 0.78, layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_chest', shape: PlateShapeType.hexagon, center: Offset(0, -6), size: Size(96, 92), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_head', shape: PlateShapeType.petal, center: Offset(0, -84), size: Size(60, 82), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_boot_l', shape: PlateShapeType.roundedRect, center: Offset(-80, 102), size: Size(52, 62), initialAngle: 0.25, layer: 9, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm66_boot_r', shape: PlateShapeType.roundedRect, center: Offset(80, 102), size: Size(52, 62), initialAngle: -0.25, layer: 10, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 66,
      name: 'Cyber Acrobat',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 142,
      seed: 6611,
      keyLockPairs: 2,
    );
  }

  /// Level 67: Design 5 Variant — Dual-Blaster Sky Corsair!
  static LevelDefinition _m67SkyCorsair() {
    const plates = [
      PlateSpec(id: 'm67_w_coat', shape: PlateShapeType.trapezoid, center: Offset(0, 18), size: Size(184, 214), initialAngle: math.pi, layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm67_g_l', shape: PlateShapeType.pillBar, center: Offset(-84, -56), size: Size(32, 114), initialAngle: -0.24, layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_g_r', shape: PlateShapeType.pillBar, center: Offset(84, -56), size: Size(32, 114), initialAngle: 0.24, layer: 2, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_brim', shape: PlateShapeType.crescent, center: Offset(0, -98), size: Size(148, 64), initialAngle: math.pi, layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_crown', shape: PlateShapeType.triangle, center: Offset(0, -120), size: Size(92, 56), layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_chest', shape: PlateShapeType.hexagon, center: Offset(0, -24), size: Size(118, 102), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_sash1', shape: PlateShapeType.pillBar, center: Offset(0, 12), size: Size(146, 28), initialAngle: 0.36, layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_sash2', shape: PlateShapeType.pillBar, center: Offset(0, 12), size: Size(146, 28), initialAngle: -0.36, layer: 7, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_boot_l', shape: PlateShapeType.pillBar, center: Offset(-46, 86), size: Size(44, 122), initialAngle: 0.26, layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_boot_r', shape: PlateShapeType.pillBar, center: Offset(46, 86), size: Size(44, 122), initialAngle: -0.26, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm67_buckle', shape: PlateShapeType.diamond, center: Offset(0, 22), size: Size(76, 76), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 67,
      name: 'Sky Corsair',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 145,
      seed: 6712,
      keyLockPairs: 2,
    );
  }

  /// Level 68: Design 1 Variant — Heavy Steel-Plated Panda Mech!
  static LevelDefinition _m68PandaMech() {
    const plates = [
      PlateSpec(id: 'm68_w_head', shape: PlateShapeType.circle, center: Offset(0, -34), size: Size(194, 180), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm68_w_body', shape: PlateShapeType.roundedRect, center: Offset(0, 74), size: Size(176, 118), layer: 1, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm68_ear_l', shape: PlateShapeType.hexagon, center: Offset(-78, -104), size: Size(72, 70), layer: 2, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_ear_r', shape: PlateShapeType.hexagon, center: Offset(78, -104), size: Size(72, 70), layer: 3, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_head', shape: PlateShapeType.hexagon, center: Offset(0, -34), size: Size(172, 156), layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_visor', shape: PlateShapeType.pillBar, center: Offset(0, -40), size: Size(148, 38), layer: 5, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_jaw', shape: PlateShapeType.trapezoid, center: Offset(0, 6), size: Size(106, 56), layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_core', shape: PlateShapeType.cross, center: Offset(0, 64), size: Size(148, 116), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_paw_l', shape: PlateShapeType.roundedRect, center: Offset(-58, 92), size: Size(60, 74), layer: 8, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_paw_r', shape: PlateShapeType.roundedRect, center: Offset(58, 92), size: Size(60, 74), layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm68_badge', shape: PlateShapeType.diamond, center: Offset(0, 64), size: Size(84, 78), layer: 10, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 68,
      name: 'Panda Mech',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 148,
      seed: 6813,
      keyLockPairs: 2,
    );
  }

  /// Level 69: Design 7 Variant — Stormy Palm Island with Diagonal Wind Bars!
  static LevelDefinition _m69StormyPalm() {
    const plates = [
      PlateSpec(id: 'm69_w_isl', shape: PlateShapeType.crescent, center: Offset(0, 110), size: Size(228, 98), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm69_w_tr', shape: PlateShapeType.trapezoid, center: Offset(-12, 32), size: Size(92, 144), initialAngle: math.pi + 0.16, layer: 1, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm69_s_isl', shape: PlateShapeType.crescent, center: Offset(-12, 108), size: Size(184, 76), layer: 2, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_s_tr', shape: PlateShapeType.pillBar, center: Offset(-10, 32), size: Size(44, 134), initialAngle: 0.16, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_fr1', shape: PlateShapeType.crescent, center: Offset(-78, -56), size: Size(124, 56), initialAngle: -0.42, layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_fr2', shape: PlateShapeType.crescent, center: Offset(-18, -100), size: Size(134, 58), initialAngle: 0.34, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_fr3', shape: PlateShapeType.crescent, center: Offset(66, -78), size: Size(136, 58), initialAngle: -0.18, layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_fr4', shape: PlateShapeType.crescent, center: Offset(78, -10), size: Size(134, 58), initialAngle: 0.56, layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_wind1', shape: PlateShapeType.pillBar, center: Offset(0, -48), size: Size(192, 28), initialAngle: -0.24, layer: 8, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_wind2', shape: PlateShapeType.pillBar, center: Offset(0, 14), size: Size(176, 28), initialAngle: 0.24, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm69_coco', shape: PlateShapeType.hexagon, center: Offset(2, -36), size: Size(84, 80), layer: 10, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 69,
      name: 'Stormy Palm',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 11,
      colorCount: 7,
      rewardCoins: 150,
      seed: 6914,
      keyLockPairs: 2,
    );
  }

  /// Level 70: Design 6 Variant — 4-Spire Grand Steel Castle!
  static LevelDefinition _m70GrandCastle() {
    const plates = [
      PlateSpec(id: 'm70_w_keep', shape: PlateShapeType.roundedRect, center: Offset(0, 44), size: Size(216, 178), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm70_sp1', shape: PlateShapeType.triangle, center: Offset(-86, 36), size: Size(66, 62), layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_sp2', shape: PlateShapeType.triangle, center: Offset(86, 36), size: Size(66, 62), layer: 2, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_sp3', shape: PlateShapeType.triangle, center: Offset(-42, -116), size: Size(82, 68), layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_sp4', shape: PlateShapeType.triangle, center: Offset(42, -110), size: Size(76, 64), layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_tw1', shape: PlateShapeType.roundedRect, center: Offset(-42, -56), size: Size(56, 78), layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_tw2', shape: PlateShapeType.roundedRect, center: Offset(42, -52), size: Size(54, 72), layer: 6, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_ram1', shape: PlateShapeType.roundedRect, center: Offset(0, -10), size: Size(192, 40), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_ram2', shape: PlateShapeType.roundedRect, center: Offset(0, 96), size: Size(206, 44), layer: 8, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_m1', shape: PlateShapeType.triangle, center: Offset(-32, 42), size: Size(112, 76), initialAngle: 0.32, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_m2', shape: PlateShapeType.triangle, center: Offset(32, 42), size: Size(112, 76), initialAngle: -2.82, layer: 10, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm70_gate', shape: PlateShapeType.diamond, center: Offset(0, 46), size: Size(96, 96), layer: 11, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 70,
      name: 'Grand Castle',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 152,
      seed: 7015,
      keyLockPairs: 2,
    );
  }

  /// Level 71: Design 3 Variant — Shadow Hero with Interlocked Steel Crossbars!
  static LevelDefinition _m71ShadowHero() {
    const plates = [
      PlateSpec(id: 'm71_w_bg', shape: PlateShapeType.diamond, center: Offset.zero, size: Size(232, 232), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm71_cape', shape: PlateShapeType.trapezoid, center: Offset(0, 26), size: Size(194, 168), initialAngle: math.pi, layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_arm_l', shape: PlateShapeType.pillBar, center: Offset(-74, -56), size: Size(124, 34), initialAngle: 0.56, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_arm_r', shape: PlateShapeType.pillBar, center: Offset(74, -56), size: Size(124, 34), initialAngle: -0.56, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_leg_l', shape: PlateShapeType.pillBar, center: Offset(-62, 68), size: Size(124, 36), initialAngle: 0.48, layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_leg_r', shape: PlateShapeType.pillBar, center: Offset(62, 68), size: Size(124, 36), initialAngle: -0.48, layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_cross', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(188, 188), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_torso', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(126, 118), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_head', shape: PlateShapeType.petal, center: Offset(0, -86), size: Size(62, 82), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_belt', shape: PlateShapeType.pillBar, center: Offset(0, 36), size: Size(144, 28), layer: 9, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm71_crest', shape: PlateShapeType.diamond, center: Offset(0, -6), size: Size(88, 88), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 71,
      name: 'Shadow Hero',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 155,
      seed: 7116,
      keyLockPairs: 2,
    );
  }

  /// Level 72: Design 5 Variant — Captain's Armory (Ornate Hat + Crossed Blasters + Breastplate!).
  static LevelDefinition _m72CaptainArmory() {
    const plates = [
      PlateSpec(id: 'm72_w_sh', shape: PlateShapeType.hexagon, center: Offset(0, 10), size: Size(224, 220), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm72_brim', shape: PlateShapeType.crescent, center: Offset(0, -96), size: Size(164, 68), initialAngle: math.pi, layer: 1, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_hat', shape: PlateShapeType.triangle, center: Offset(0, -118), size: Size(96, 56), layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_b1', shape: PlateShapeType.pillBar, center: Offset(0, 12), size: Size(216, 32), initialAngle: 0.68, layer: 3, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_b2', shape: PlateShapeType.pillBar, center: Offset(0, 12), size: Size(216, 32), initialAngle: -0.68, layer: 4, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_sh_l', shape: PlateShapeType.circle, center: Offset(-68, -22), size: Size(72, 72), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_sh_r', shape: PlateShapeType.circle, center: Offset(68, -22), size: Size(72, 72), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_chest', shape: PlateShapeType.trapezoid, center: Offset(0, 12), size: Size(146, 126), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_belt', shape: PlateShapeType.pillBar, center: Offset(0, 68), size: Size(168, 30), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm72_ring', shape: PlateShapeType.ring, center: Offset(0, 8), size: Size(128, 128), layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel, arcThickness: 26),
      PlateSpec(id: 'm72_core', shape: PlateShapeType.diamond, center: Offset(0, 8), size: Size(84, 84), layer: 10, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 72,
      name: 'Captain Armory',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 158,
      seed: 7217,
      keyLockPairs: 2,
    );
  }

  /// Level 73: Design 4 Variant — Royal Spearman Guardian with Dual Plumes & Spear!
  static LevelDefinition _m73RoyalSpearman() {
    const plates = [
      PlateSpec(id: 'm73_w_bg', shape: PlateShapeType.trapezoid, center: Offset(0, 32), size: Size(216, 206), initialAngle: math.pi, layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm73_spear', shape: PlateShapeType.pillBar, center: Offset(-100, 0), size: Size(26, 250), layer: 1, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_tip', shape: PlateShapeType.triangle, center: Offset(-100, -122), size: Size(44, 46), layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_pl1', shape: PlateShapeType.crescent, center: Offset(-46, -104), size: Size(122, 60), initialAngle: -0.75, layer: 3, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_pl2', shape: PlateShapeType.crescent, center: Offset(46, -104), size: Size(122, 60), initialAngle: 0.75, layer: 4, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_sh', shape: PlateShapeType.pillBar, center: Offset(6, -34), size: Size(164, 38), layer: 5, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_armor', shape: PlateShapeType.hexagon, center: Offset(6, 4), size: Size(124, 114), layer: 6, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_shield', shape: PlateShapeType.diamond, center: Offset(66, 28), size: Size(106, 134), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_sk_l', shape: PlateShapeType.pillBar, center: Offset(-30, 86), size: Size(44, 114), initialAngle: 0.22, layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_sk_r', shape: PlateShapeType.pillBar, center: Offset(38, 86), size: Size(44, 114), initialAngle: -0.22, layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_head', shape: PlateShapeType.petal, center: Offset(6, -76), size: Size(56, 72), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm73_belt', shape: PlateShapeType.pillBar, center: Offset(6, 42), size: Size(138, 28), layer: 11, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 73,
      name: 'Royal Spearman',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 160,
      seed: 7318,
      keyLockPairs: 2,
    );
  }

  /// Level 74: Design 6 × Design 4 Fusion — Twin-Spire Palace Bastion with Sweeping Plumes!
  static LevelDefinition _m74PalaceBastion() {
    const plates = [
      PlateSpec(id: 'm74_w_keep', shape: PlateShapeType.roundedRect, center: Offset(0, 38), size: Size(220, 184), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm74_pl_l', shape: PlateShapeType.crescent, center: Offset(-56, -104), size: Size(126, 62), initialAngle: -0.68, layer: 1, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_pl_r', shape: PlateShapeType.crescent, center: Offset(56, -104), size: Size(126, 62), initialAngle: 0.68, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_tw_l', shape: PlateShapeType.roundedRect, center: Offset(-74, 34), size: Size(58, 162), layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_tw_r', shape: PlateShapeType.roundedRect, center: Offset(74, 34), size: Size(58, 162), layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_sp_l', shape: PlateShapeType.triangle, center: Offset(-74, -62), size: Size(76, 64), layer: 5, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_sp_r', shape: PlateShapeType.triangle, center: Offset(74, -62), size: Size(76, 64), layer: 6, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_wall1', shape: PlateShapeType.pillBar, center: Offset(0, -14), size: Size(196, 36), layer: 7, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_wall2', shape: PlateShapeType.pillBar, center: Offset(0, 88), size: Size(196, 36), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_cross', shape: PlateShapeType.cross, center: Offset(0, 36), size: Size(164, 146), initialAngle: 0.78, layer: 9, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm74_gate', shape: PlateShapeType.hexagon, center: Offset(0, 36), size: Size(116, 112), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 74,
      name: 'Palace Bastion',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 165,
      seed: 7419,
      keyLockPairs: 3,
    );
  }

  /// Level 75: MASTER TIER FINALE BOSS — Master Steel Crown (Castle Spires + Warrior Plumes + Steel Mosaic!).
  static LevelDefinition _m75MasterSteelCrownBoss() {
    const plates = [
      PlateSpec(id: 'm75_w_base', shape: PlateShapeType.hexagon, center: Offset(0, 12), size: Size(238, 228), layer: 0, color: PlatePalette.woodTerracotta, material: PlateMaterial.woodPlank),
      PlateSpec(id: 'm75_pl_l', shape: PlateShapeType.crescent, center: Offset(-58, -104), size: Size(128, 62), initialAngle: -0.72, layer: 1, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_pl_r', shape: PlateShapeType.crescent, center: Offset(58, -104), size: Size(128, 62), initialAngle: 0.72, layer: 2, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_sp_l', shape: PlateShapeType.triangle, center: Offset(-70, -28), size: Size(94, 118), initialAngle: -0.18, layer: 3, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_sp_r', shape: PlateShapeType.triangle, center: Offset(70, -28), size: Size(94, 118), initialAngle: 0.18, layer: 4, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_sp_c', shape: PlateShapeType.triangle, center: Offset(0, -52), size: Size(116, 134), layer: 5, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_rim', shape: PlateShapeType.roundedRect, center: Offset(0, 76), size: Size(216, 48), layer: 6, color: PlatePalette.steelDark, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_cross', shape: PlateShapeType.cross, center: Offset(0, 12), size: Size(192, 186), layer: 7, color: PlatePalette.steelMid, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_bar', shape: PlateShapeType.pillBar, center: Offset(0, 42), size: Size(202, 34), layer: 8, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_d_l', shape: PlateShapeType.diamond, center: Offset(-46, -4), size: Size(98, 98), layer: 9, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_d_r', shape: PlateShapeType.diamond, center: Offset(46, -4), size: Size(98, 98), layer: 10, color: PlatePalette.steelLight, material: PlateMaterial.brushedSteel),
      PlateSpec(id: 'm75_core', shape: PlateShapeType.hexagon, center: Offset(0, 10), size: Size(106, 102), layer: 11, color: PlatePalette.royalGold, material: PlateMaterial.royalGold),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 75,
      name: 'Master Steel Crown',
      tier: LevelTier.master,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 190,
      seed: 7520,
      keyLockPairs: 3,
      isBoss: true,
      mechanicHint: 'Master Tier Finale — Clear to unlock Royal Master Theme & Legend Tier!',
    );
  }
}
