import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'level_builder_helpers.dart';

/// 20 handcrafted Legend-tier levels (Levels 76-95).
/// Combines Ice (frozen) screws, multi-key lock chains, all 8 screw colors,
/// Hexagon & Cross boss shells, and 11-15 dense layered plates.
class LegendLevels {
  LegendLevels._();

  static bool handles(int levelNumber) => levelNumber >= 76 && levelNumber <= 95;

  static LevelDefinition generate(int levelNumber) {
    final base = _generateSlot(levelNumber - 20);
    return LevelDefinition(
      levelNumber: levelNumber,
      name: base.name,
      plates: base.plates,
      screws: base.screws,
      rewardCoins: base.rewardCoins,
      tier: LevelTier.legend,
      isBoss: base.isBoss,
      mechanicHint: base.mechanicHint,
    );
  }

  static LevelDefinition _generateSlot(int slot) {
    switch (slot) {
      case 56:
        return _l56FrostAwakening();
      case 57:
        return _l57GlacierCross();
      case 58:
        return _l58ObsidianOrbit();
      case 59:
        return _l59DragonWings();
      case 60:
        return _l60FrozenMandala();
      case 61:
        return _l61ImperialLock();
      case 62:
        return _l62CryoTurbine();
      case 63:
        return _l63PrismLabyrinth();
      case 64:
        return _l64TwinPhoenix();
      case 65:
        return _l65StarReactorBoss();
      case 66:
        return _l66InfinityVault();
      case 67:
        return _l67SolarCitadel();
      case 68:
        return _l68CrystalHydra();
      case 69:
        return _l69ChronoMatrix();
      case 70:
        return _l70ValkyrieShield();
      case 71:
        return _l71AbyssalGear();
      case 72:
        return _l72CelestialDome();
      case 73:
        return _l73TitanForge();
      case 74:
        return _l74EclipseSovereign();
      case 75:
        return _l75UltimateLegendBoss();
      default:
        return _l56FrostAwakening();
    }
  }

  /// Level 56: Legend debut — introduces Ice (frozen) screws! (36 screws, 11 plates)
  static LevelDefinition _l56FrostAwakening() {
    const plates = [
      PlateSpec(id: 'lg56_0', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(242, 236), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg56_1', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 1, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.75, sweepAngle: math.pi * 0.9, arcThickness: 32),
      PlateSpec(id: 'lg56_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 2, color: PlatePalette.teal, startAngle: math.pi * 0.25, sweepAngle: math.pi * 0.9, arcThickness: 32),
      PlateSpec(id: 'lg56_3', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(192, 192), layer: 3, color: PlatePalette.lavender),
      PlateSpec(id: 'lg56_4', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(198, 198), layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg56_5', shape: PlateShapeType.roundedRect, center: Offset(-52, 0), size: Size(36, 174), initialAngle: -0.18, layer: 5, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg56_6', shape: PlateShapeType.roundedRect, center: Offset(52, 0), size: Size(36, 174), initialAngle: 0.18, layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg56_7', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(146, 142), layer: 7, color: PlatePalette.coral),
      PlateSpec(id: 'lg56_8', shape: PlateShapeType.arrow, center: Offset(0, -34), size: Size(168, 36), initialAngle: 0.15, layer: 8, color: PlatePalette.softPink),
      PlateSpec(id: 'lg56_9', shape: PlateShapeType.arrow, center: Offset(0, 34), size: Size(168, 36), initialAngle: math.pi + 0.15, layer: 9, color: PlatePalette.teal),
      PlateSpec(id: 'lg56_10', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(106, 106), layer: 10, color: PlatePalette.skyBlue),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 56,
      name: 'Frost Awakening',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 165,
      seed: 5601,
      keyLockPairs: 1,
      frozenCount: 3,
      mechanicHint: 'Legend Ice Seals — tap frosted screws twice to shatter ice!',
    );
  }

  /// Level 57: Dual rotated glacier crosses with icy corner seals. (36 screws, 11 plates)
  static LevelDefinition _l57GlacierCross() {
    const plates = [
      PlateSpec(id: 'lg57_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(242, 242), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg57_1', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(234, 234), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg57_2', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(224, 224), initialAngle: math.pi / 4, layer: 2, color: PlatePalette.teal),
      PlateSpec(id: 'lg57_3', shape: PlateShapeType.triangle, center: Offset(-58, -58), size: Size(100, 94), initialAngle: -0.78, layer: 3, color: PlatePalette.lavender),
      PlateSpec(id: 'lg57_4', shape: PlateShapeType.triangle, center: Offset(58, -58), size: Size(100, 94), initialAngle: 0.78, layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg57_5', shape: PlateShapeType.triangle, center: Offset(-58, 58), size: Size(100, 94), initialAngle: -2.35, layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'lg57_6', shape: PlateShapeType.triangle, center: Offset(58, 58), size: Size(100, 94), initialAngle: 2.35, layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg57_7', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(156, 152), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg57_8', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(194, 36), initialAngle: 0.38, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg57_9', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(194, 36), initialAngle: -0.38, layer: 9, color: PlatePalette.teal),
      PlateSpec(id: 'lg57_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(118, 118), layer: 10, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 57,
      name: 'Glacier Cross',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 170,
      seed: 5702,
      keyLockPairs: 2,
      frozenCount: 4,
    );
  }

  /// Level 58: 4 concentric obsidian arc shells over a hex vault. (36 screws, 11 plates)
  static LevelDefinition _l58ObsidianOrbit() {
    const plates = [
      PlateSpec(id: 'lg58_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(242, 242), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg58_1', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 1, color: PlatePalette.lavender, startAngle: 0.0, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg58_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 2, color: PlatePalette.skyBlue, startAngle: math.pi * 1.0, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg58_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(184, 184), layer: 3, color: PlatePalette.mintGreen, startAngle: -math.pi * 0.45, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg58_4', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(184, 184), layer: 4, color: PlatePalette.coral, startAngle: math.pi * 0.55, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg58_5', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(134, 134), layer: 5, color: PlatePalette.warmYellow, startAngle: 0.25, sweepAngle: math.pi * 1.15, arcThickness: 30),
      PlateSpec(id: 'lg58_6', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(204, 204), initialAngle: 0.35, layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'lg58_7', shape: PlateShapeType.roundedRect, center: Offset(-46, 0), size: Size(36, 174), initialAngle: 0.22, layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg58_8', shape: PlateShapeType.roundedRect, center: Offset(46, 0), size: Size(36, 174), initialAngle: -0.22, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg58_9', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(124, 120), layer: 9, color: PlatePalette.lavender),
      PlateSpec(id: 'lg58_10', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(168, 36), initialAngle: -0.58, layer: 10, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 58,
      name: 'Obsidian Orbit',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 12,
      colorCount: 7,
      rewardCoins: 170,
      seed: 5803,
      keyLockPairs: 2,
      frozenCount: 4,
    );
  }

  /// Level 59: Sweeping Dragon Wings — all 8 ScrewColors debut! (39 screws, 12 plates)
  static LevelDefinition _l59DragonWings() {
    const plates = [
      PlateSpec(id: 'lg59_0', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(240, 240), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg59_1', shape: PlateShapeType.arrow, center: Offset(-60, -56), size: Size(146, 38), initialAngle: -2.52, layer: 1, color: PlatePalette.coral),
      PlateSpec(id: 'lg59_2', shape: PlateShapeType.arrow, center: Offset(60, -56), size: Size(146, 38), initialAngle: -0.62, layer: 2, color: PlatePalette.coral),
      PlateSpec(id: 'lg59_3', shape: PlateShapeType.arrow, center: Offset(-68, 0), size: Size(150, 38), initialAngle: -2.92, layer: 3, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg59_4', shape: PlateShapeType.arrow, center: Offset(68, 0), size: Size(150, 38), initialAngle: -0.22, layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg59_5', shape: PlateShapeType.arrow, center: Offset(-58, 56), size: Size(144, 38), initialAngle: 2.52, layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'lg59_6', shape: PlateShapeType.arrow, center: Offset(58, 56), size: Size(144, 38), initialAngle: 0.62, layer: 6, color: PlatePalette.lavender),
      PlateSpec(id: 'lg59_7', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(156, 152), layer: 7, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg59_8', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(40, 206), layer: 8, color: PlatePalette.teal),
      PlateSpec(id: 'lg59_9', shape: PlateShapeType.roundedRect, center: Offset(0, -28), size: Size(188, 36), layer: 9, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg59_10', shape: PlateShapeType.roundedRect, center: Offset(0, 32), size: Size(188, 36), layer: 10, color: PlatePalette.softPink),
      PlateSpec(id: 'lg59_11', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(116, 116), layer: 11, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 59,
      name: 'Dragon Wings',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 13,
      colorCount: 8,
      rewardCoins: 175,
      seed: 5904,
      keyLockPairs: 2,
      frozenCount: 4,
    );
  }

  /// Level 60: Symmetrical Frozen Mandala with all 8 colors. (39 screws, 12 plates)
  static LevelDefinition _l60FrozenMandala() {
    const plates = [
      PlateSpec(id: 'lg60_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(242, 242), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg60_1', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(220, 214), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg60_2', shape: PlateShapeType.triangle, center: Offset(0, -60), size: Size(120, 98), layer: 2, color: PlatePalette.teal),
      PlateSpec(id: 'lg60_3', shape: PlateShapeType.triangle, center: Offset(60, 0), size: Size(120, 98), initialAngle: math.pi / 2, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg60_4', shape: PlateShapeType.triangle, center: Offset(0, 60), size: Size(120, 98), initialAngle: math.pi, layer: 4, color: PlatePalette.lavender),
      PlateSpec(id: 'lg60_5', shape: PlateShapeType.triangle, center: Offset(-60, 0), size: Size(120, 98), initialAngle: -math.pi / 2, layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'lg60_6', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(210, 210), initialAngle: 0.78, layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg60_7', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(166, 166), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg60_8', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(176, 176), layer: 8, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.65, sweepAngle: math.pi * 0.85, arcThickness: 30),
      PlateSpec(id: 'lg60_9', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(176, 176), layer: 9, color: PlatePalette.mintGreen, startAngle: math.pi * 0.35, sweepAngle: math.pi * 0.85, arcThickness: 30),
      PlateSpec(id: 'lg60_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(134, 134), layer: 10, color: PlatePalette.lavender),
      PlateSpec(id: 'lg60_11', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(96, 92), layer: 11, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 60,
      name: 'Frozen Mandala',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 13,
      colorCount: 8,
      rewardCoins: 180,
      seed: 6005,
      keyLockPairs: 2,
      frozenCount: 5,
    );
  }

  /// Level 61: Double-vault locking bars over nested hex & diamond. (39 screws, 12 plates)
  static LevelDefinition _l61ImperialLock() {
    const plates = [
      PlateSpec(id: 'lg61_0', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(238, 224), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg61_1', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(204, 198), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'lg61_2', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(176, 176), layer: 2, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg61_3', shape: PlateShapeType.roundedRect, center: Offset(0, -78), size: Size(216, 36), layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg61_4', shape: PlateShapeType.roundedRect, center: Offset(0, 78), size: Size(216, 36), layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'lg61_5', shape: PlateShapeType.roundedRect, center: Offset(-78, 0), size: Size(36, 200), layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg61_6', shape: PlateShapeType.roundedRect, center: Offset(78, 0), size: Size(36, 200), layer: 6, color: PlatePalette.coral),
      PlateSpec(id: 'lg61_7', shape: PlateShapeType.roundedRect, center: Offset(0, -30), size: Size(184, 36), initialAngle: 0.24, layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg61_8', shape: PlateShapeType.roundedRect, center: Offset(0, 30), size: Size(184, 36), initialAngle: -0.24, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg61_9', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(162, 162), layer: 9, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg61_10', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(176, 36), initialAngle: -0.75, layer: 10, color: PlatePalette.lavender),
      PlateSpec(id: 'lg61_11', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(98, 94), layer: 11, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 61,
      name: 'Imperial Lock',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 13,
      colorCount: 8,
      rewardCoins: 185,
      seed: 6106,
      keyLockPairs: 2,
      frozenCount: 5,
    );
  }

  /// Level 62: 6-blade Cryo Turbine with frozen inner ring. (39 screws, 12 plates)
  static LevelDefinition _l62CryoTurbine() {
    final bladeColors = [
      PlatePalette.skyBlue,
      PlatePalette.teal,
      PlatePalette.mintGreen,
      PlatePalette.lavender,
      PlatePalette.softPink,
      PlatePalette.warmYellow,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'lg62_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(242, 242), layer: 0, color: PlatePalette.greyBase),
      const PlateSpec(id: 'lg62_1', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 1, color: PlatePalette.skyBlue, startAngle: 0, sweepAngle: math.pi * 0.9, arcThickness: 30),
      const PlateSpec(id: 'lg62_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 2, color: PlatePalette.teal, startAngle: math.pi, sweepAngle: math.pi * 0.9, arcThickness: 30),
      const PlateSpec(id: 'lg62_3', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(176, 172), layer: 3, color: PlatePalette.lavender),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'lg62_blade_$i',
          shape: PlateShapeType.arrow,
          center: Offset(math.cos(a) * 52, math.sin(a) * 52),
          size: const Size(140, 36),
          initialAngle: a - 0.25,
          layer: 4 + i,
          color: bladeColors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'lg62_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(144, 144), initialAngle: 0.4, layer: 10, color: PlatePalette.coral));
    plates.add(const PlateSpec(id: 'lg62_11', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(102, 102), layer: 11, color: PlatePalette.warmYellow));

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 62,
      name: 'Cryo Turbine',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 13,
      colorCount: 8,
      rewardCoins: 185,
      seed: 6207,
      keyLockPairs: 2,
      frozenCount: 5,
    );
  }

  /// Level 63: Interwoven 12-plate Prism Labyrinth. (39 screws, 12 plates)
  static LevelDefinition _l63PrismLabyrinth() {
    const plates = [
      PlateSpec(id: 'lg63_0', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(240, 236), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg63_1', shape: PlateShapeType.roundedRect, center: Offset(-54, -76), size: Size(124, 36), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg63_2', shape: PlateShapeType.roundedRect, center: Offset(54, 76), size: Size(124, 36), layer: 2, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg63_3', shape: PlateShapeType.roundedRect, center: Offset(-76, 46), size: Size(36, 134), layer: 3, color: PlatePalette.lavender),
      PlateSpec(id: 'lg63_4', shape: PlateShapeType.roundedRect, center: Offset(76, -46), size: Size(36, 134), layer: 4, color: PlatePalette.coral),
      PlateSpec(id: 'lg63_5', shape: PlateShapeType.triangle, center: Offset(-46, -24), size: Size(122, 114), initialAngle: -0.3, layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg63_6', shape: PlateShapeType.triangle, center: Offset(46, 24), size: Size(122, 114), initialAngle: math.pi - 0.3, layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'lg63_7', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(190, 190), layer: 7, color: PlatePalette.softPink, startAngle: -math.pi * 0.25, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg63_8', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(190, 190), layer: 8, color: PlatePalette.skyBlue, startAngle: math.pi * 0.75, sweepAngle: math.pi * 0.95, arcThickness: 32),
      PlateSpec(id: 'lg63_9', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(168, 168), layer: 9, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg63_10', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(188, 36), initialAngle: 0.72, layer: 10, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg63_11', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(108, 104), layer: 11, color: PlatePalette.lavender),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 63,
      name: 'Prism Labyrinth',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 13,
      colorCount: 8,
      rewardCoins: 190,
      seed: 6308,
      keyLockPairs: 2,
      frozenCount: 5,
    );
  }

  /// Level 64: Twin Phoenix soaring arcs + diamond crests. (42 screws, 13 plates)
  static LevelDefinition _l64TwinPhoenix() {
    const plates = [
      PlateSpec(id: 'lg64_0', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(242, 236), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg64_1', shape: PlateShapeType.arc, center: Offset(0, -18), size: Size(220, 220), layer: 1, color: PlatePalette.coral, startAngle: -math.pi * 0.92, sweepAngle: math.pi * 0.84, arcThickness: 34),
      PlateSpec(id: 'lg64_2', shape: PlateShapeType.arc, center: Offset(0, 18), size: Size(220, 220), layer: 2, color: PlatePalette.warmYellow, startAngle: math.pi * 0.08, sweepAngle: math.pi * 0.84, arcThickness: 34),
      PlateSpec(id: 'lg64_3', shape: PlateShapeType.diamond, center: Offset(-56, -42), size: Size(112, 112), layer: 3, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg64_4', shape: PlateShapeType.diamond, center: Offset(56, -42), size: Size(112, 112), layer: 4, color: PlatePalette.teal),
      PlateSpec(id: 'lg64_5', shape: PlateShapeType.diamond, center: Offset(-56, 42), size: Size(112, 112), layer: 5, color: PlatePalette.lavender),
      PlateSpec(id: 'lg64_6', shape: PlateShapeType.diamond, center: Offset(56, 42), size: Size(112, 112), layer: 6, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg64_7', shape: PlateShapeType.arrow, center: Offset(-36, 0), size: Size(148, 36), initialAngle: math.pi, layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg64_8', shape: PlateShapeType.arrow, center: Offset(36, 0), size: Size(148, 36), initialAngle: 0, layer: 8, color: PlatePalette.coral),
      PlateSpec(id: 'lg64_9', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(176, 176), layer: 9, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg64_10', shape: PlateShapeType.triangle, center: Offset(0, -30), size: Size(124, 110), layer: 10, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg64_11', shape: PlateShapeType.triangle, center: Offset(0, 30), size: Size(124, 110), initialAngle: math.pi, layer: 11, color: PlatePalette.lavender),
      PlateSpec(id: 'lg64_12', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(100, 96), layer: 12, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 64,
      name: 'Twin Phoenix',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 14,
      colorCount: 8,
      rewardCoins: 195,
      seed: 6409,
      keyLockPairs: 3,
      frozenCount: 6,
    );
  }

  /// Level 65: LEGEND MID-BOSS — Star Reactor! (42 screws, 14 plates)
  static LevelDefinition _l65StarReactorBoss() {
    const plates = [
      PlateSpec(id: 'lg65_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(244, 244), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg65_1', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 1, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.95, sweepAngle: math.pi * 0.44, arcThickness: 32),
      PlateSpec(id: 'lg65_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 2, color: PlatePalette.mintGreen, startAngle: -math.pi * 0.45, sweepAngle: math.pi * 0.44, arcThickness: 32),
      PlateSpec(id: 'lg65_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 3, color: PlatePalette.coral, startAngle: math.pi * 0.05, sweepAngle: math.pi * 0.44, arcThickness: 32),
      PlateSpec(id: 'lg65_4', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 4, color: PlatePalette.lavender, startAngle: math.pi * 0.55, sweepAngle: math.pi * 0.44, arcThickness: 32),
      PlateSpec(id: 'lg65_5', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(192, 186), layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg65_6', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(204, 204), layer: 6, color: PlatePalette.teal),
      PlateSpec(id: 'lg65_7', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(188, 188), initialAngle: math.pi / 4, layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg65_8', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(156, 156), layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg65_9', shape: PlateShapeType.arrow, center: Offset(0, -44), size: Size(156, 34), initialAngle: 0.14, layer: 9, color: PlatePalette.coral),
      PlateSpec(id: 'lg65_10', shape: PlateShapeType.arrow, center: Offset(0, 44), size: Size(156, 34), initialAngle: math.pi + 0.14, layer: 10, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg65_11', shape: PlateShapeType.roundedRect, center: Offset(-40, 0), size: Size(34, 158), initialAngle: -0.18, layer: 11, color: PlatePalette.lavender),
      PlateSpec(id: 'lg65_12', shape: PlateShapeType.roundedRect, center: Offset(40, 0), size: Size(34, 158), initialAngle: 0.18, layer: 12, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg65_13', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(106, 102), layer: 13, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 65,
      name: 'Star Reactor',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 14,
      colorCount: 8,
      rewardCoins: 220,
      seed: 6510,
      keyLockPairs: 3,
      frozenCount: 6,
      isBoss: true,
      mechanicHint: 'Legend Mid-Boss — Peel the 4-arc reactor shell!',
    );
  }

  /// Level 66: Figure-8 Infinity Vault. (42 screws, 13 plates)
  static LevelDefinition _l66InfinityVault() {
    const plates = [
      PlateSpec(id: 'lg66_0', shape: PlateShapeType.circle, center: Offset(0, -48), size: Size(176, 176), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg66_1', shape: PlateShapeType.circle, center: Offset(0, 48), size: Size(176, 176), layer: 1, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg66_2', shape: PlateShapeType.arc, center: Offset(0, -48), size: Size(174, 174), layer: 2, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.9, sweepAngle: math.pi * 1.1, arcThickness: 32),
      PlateSpec(id: 'lg66_3', shape: PlateShapeType.arc, center: Offset(0, 48), size: Size(174, 174), layer: 3, color: PlatePalette.teal, startAngle: math.pi * 0.1, sweepAngle: math.pi * 1.1, arcThickness: 32),
      PlateSpec(id: 'lg66_4', shape: PlateShapeType.hexagon, center: Offset(0, -48), size: Size(124, 120), layer: 4, color: PlatePalette.lavender),
      PlateSpec(id: 'lg66_5', shape: PlateShapeType.hexagon, center: Offset(0, 48), size: Size(124, 120), layer: 5, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg66_6', shape: PlateShapeType.roundedRect, center: Offset(-60, 0), size: Size(36, 194), initialAngle: 0.14, layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg66_7', shape: PlateShapeType.roundedRect, center: Offset(60, 0), size: Size(36, 194), initialAngle: -0.14, layer: 7, color: PlatePalette.coral),
      PlateSpec(id: 'lg66_8', shape: PlateShapeType.cross, center: Offset(0, -44), size: Size(126, 126), layer: 8, color: PlatePalette.softPink),
      PlateSpec(id: 'lg66_9', shape: PlateShapeType.cross, center: Offset(0, 44), size: Size(126, 126), layer: 9, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg66_10', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(206, 38), layer: 10, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg66_11', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(126, 126), layer: 11, color: PlatePalette.lavender),
      PlateSpec(id: 'lg66_12', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(166, 36), initialAngle: -0.62, layer: 12, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 66,
      name: 'Infinity Vault',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 14,
      colorCount: 8,
      rewardCoins: 200,
      seed: 6611,
      keyLockPairs: 3,
      frozenCount: 6,
    );
  }

  /// Level 67: Sunburst Solar Citadel. (42 screws, 13 plates)
  static LevelDefinition _l67SolarCitadel() {
    final rayColors = [
      PlatePalette.warmYellow,
      PlatePalette.coral,
      PlatePalette.softPink,
      PlatePalette.skyBlue,
      PlatePalette.mintGreen,
      PlatePalette.lavender,
      PlatePalette.teal,
      PlatePalette.warmYellow,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'lg67_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(236, 236), layer: 0, color: PlatePalette.greyBase),
      const PlateSpec(id: 'lg67_1', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(198, 194), layer: 1, color: PlatePalette.warmYellow),
    ];
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      plates.add(
        PlateSpec(
          id: 'lg67_ray_$i',
          shape: PlateShapeType.arrow,
          center: Offset(math.cos(a) * 52, math.sin(a) * 52),
          size: const Size(134, 34),
          initialAngle: a,
          layer: 2 + i,
          color: rayColors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'lg67_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(166, 166), layer: 10, color: PlatePalette.coral));
    plates.add(const PlateSpec(id: 'lg67_11', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(128, 128), layer: 11, color: PlatePalette.skyBlue));
    plates.add(const PlateSpec(id: 'lg67_12', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(96, 92), layer: 12, color: PlatePalette.warmYellow));

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 67,
      name: 'Solar Citadel',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 14,
      colorCount: 8,
      rewardCoins: 205,
      seed: 6712,
      keyLockPairs: 3,
      frozenCount: 6,
    );
  }

  /// Level 68: Triple-headed Crystal Hydra. (42 screws, 13 plates)
  static LevelDefinition _l68CrystalHydra() {
    const plates = [
      PlateSpec(id: 'lg68_0', shape: PlateShapeType.hexagon, center: Offset(0, 14), size: Size(240, 224), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg68_1', shape: PlateShapeType.triangle, center: Offset(-68, -42), size: Size(118, 122), initialAngle: -0.35, layer: 1, color: PlatePalette.teal),
      PlateSpec(id: 'lg68_2', shape: PlateShapeType.triangle, center: Offset(0, -56), size: Size(124, 126), layer: 2, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg68_3', shape: PlateShapeType.triangle, center: Offset(68, -42), size: Size(118, 122), initialAngle: 0.35, layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg68_4', shape: PlateShapeType.diamond, center: Offset(-48, 52), size: Size(124, 124), layer: 4, color: PlatePalette.lavender),
      PlateSpec(id: 'lg68_5', shape: PlateShapeType.diamond, center: Offset(48, 52), size: Size(124, 124), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'lg68_6', shape: PlateShapeType.roundedRect, center: Offset(0, -16), size: Size(216, 36), layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg68_7', shape: PlateShapeType.roundedRect, center: Offset(0, 52), size: Size(204, 36), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg68_8', shape: PlateShapeType.roundedRect, center: Offset(-46, 8), size: Size(36, 174), initialAngle: -0.26, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg68_9', shape: PlateShapeType.roundedRect, center: Offset(46, 8), size: Size(36, 174), initialAngle: 0.26, layer: 9, color: PlatePalette.teal),
      PlateSpec(id: 'lg68_10', shape: PlateShapeType.cross, center: Offset(0, 8), size: Size(168, 168), layer: 10, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg68_11', shape: PlateShapeType.arrow, center: Offset(0, -10), size: Size(172, 34), initialAngle: 0.32, layer: 11, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg68_12', shape: PlateShapeType.hexagon, center: Offset(0, 12), size: Size(106, 102), layer: 12, color: PlatePalette.coral),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 68,
      name: 'Crystal Hydra',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 14,
      colorCount: 8,
      rewardCoins: 205,
      seed: 6813,
      keyLockPairs: 3,
      frozenCount: 6,
    );
  }

  /// Level 69: Chrono Matrix — dense woven grid + diagonal master locks. (45 screws, 14 plates)
  static LevelDefinition _l69ChronoMatrix() {
    const plates = [
      PlateSpec(id: 'lg69_0', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(242, 242), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg69_1', shape: PlateShapeType.roundedRect, center: Offset(0, -82), size: Size(216, 34), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg69_2', shape: PlateShapeType.roundedRect, center: Offset(0, -28), size: Size(224, 34), layer: 2, color: PlatePalette.teal),
      PlateSpec(id: 'lg69_3', shape: PlateShapeType.roundedRect, center: Offset(0, 28), size: Size(224, 34), layer: 3, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg69_4', shape: PlateShapeType.roundedRect, center: Offset(0, 82), size: Size(216, 34), layer: 4, color: PlatePalette.lavender),
      PlateSpec(id: 'lg69_5', shape: PlateShapeType.roundedRect, center: Offset(-80, 0), size: Size(34, 214), layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg69_6', shape: PlateShapeType.roundedRect, center: Offset(-26, 0), size: Size(34, 222), layer: 6, color: PlatePalette.coral),
      PlateSpec(id: 'lg69_7', shape: PlateShapeType.roundedRect, center: Offset(26, 0), size: Size(34, 222), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg69_8', shape: PlateShapeType.roundedRect, center: Offset(80, 0), size: Size(34, 214), layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg69_9', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(172, 172), layer: 9, color: PlatePalette.teal),
      PlateSpec(id: 'lg69_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(182, 182), initialAngle: 0.78, layer: 10, color: PlatePalette.lavender),
      PlateSpec(id: 'lg69_11', shape: PlateShapeType.arrow, center: Offset(0, -24), size: Size(176, 34), initialAngle: 0.25, layer: 11, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg69_12', shape: PlateShapeType.arrow, center: Offset(0, 24), size: Size(176, 34), initialAngle: math.pi + 0.25, layer: 12, color: PlatePalette.coral),
      PlateSpec(id: 'lg69_13', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(106, 102), layer: 13, color: PlatePalette.mintGreen),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 69,
      name: 'Chrono Matrix',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 15,
      colorCount: 8,
      rewardCoins: 210,
      seed: 6914,
      keyLockPairs: 3,
      frozenCount: 7,
    );
  }

  /// Level 70: Ornate Valkyrie Shield crest with crossed spears. (45 screws, 14 plates)
  static LevelDefinition _l70ValkyrieShield() {
    const plates = [
      PlateSpec(id: 'lg70_0', shape: PlateShapeType.diamond, center: Offset(0, 4), size: Size(246, 250), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg70_1', shape: PlateShapeType.hexagon, center: Offset(0, -10), size: Size(204, 198), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'lg70_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(228, 228), layer: 2, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.85, sweepAngle: math.pi * 0.7, arcThickness: 32),
      PlateSpec(id: 'lg70_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(228, 228), layer: 3, color: PlatePalette.teal, startAngle: math.pi * 0.15, sweepAngle: math.pi * 0.7, arcThickness: 32),
      PlateSpec(id: 'lg70_4', shape: PlateShapeType.triangle, center: Offset(-58, 12), size: Size(112, 128), initialAngle: -0.42, layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg70_5', shape: PlateShapeType.triangle, center: Offset(58, 12), size: Size(112, 128), initialAngle: 0.42, layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg70_6', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(196, 196), layer: 6, color: PlatePalette.coral),
      PlateSpec(id: 'lg70_7', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(216, 36), initialAngle: -0.78, layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg70_8', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(216, 36), initialAngle: -2.36, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg70_9', shape: PlateShapeType.roundedRect, center: Offset(0, -56), size: Size(176, 34), layer: 9, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg70_10', shape: PlateShapeType.roundedRect, center: Offset(0, 58), size: Size(162, 34), layer: 10, color: PlatePalette.teal),
      PlateSpec(id: 'lg70_11', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(138, 138), layer: 11, color: PlatePalette.lavender),
      PlateSpec(id: 'lg70_12', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(126, 126), initialAngle: 0.78, layer: 12, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg70_13', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(94, 90), layer: 13, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 70,
      name: 'Valkyrie Shield',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 15,
      colorCount: 8,
      rewardCoins: 215,
      seed: 7015,
      keyLockPairs: 3,
      frozenCount: 7,
    );
  }

  /// Level 71: Double-layered 6-tooth Abyssal Gear. (45 screws, 14 plates)
  static LevelDefinition _l71AbyssalGear() {
    final gearColors = [
      PlatePalette.skyBlue,
      PlatePalette.lavender,
      PlatePalette.teal,
      PlatePalette.mintGreen,
      PlatePalette.coral,
      PlatePalette.warmYellow,
    ];
    final plates = <PlateSpec>[
      const PlateSpec(id: 'lg71_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(244, 244), layer: 0, color: PlatePalette.greyBase),
      const PlateSpec(id: 'lg71_1', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(216, 210), layer: 1, color: PlatePalette.lavender),
      const PlateSpec(id: 'lg71_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 2, color: PlatePalette.skyBlue, startAngle: 0.15, sweepAngle: math.pi * 0.85, arcThickness: 30),
      const PlateSpec(id: 'lg71_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(236, 236), layer: 3, color: PlatePalette.teal, startAngle: math.pi * 1.15, sweepAngle: math.pi * 0.85, arcThickness: 30),
    ];
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      plates.add(
        PlateSpec(
          id: 'lg71_tooth_$i',
          shape: i.isEven ? PlateShapeType.roundedRect : PlateShapeType.arrow,
          center: Offset(math.cos(a) * 56, math.sin(a) * 56),
          size: const Size(134, 36),
          initialAngle: a,
          layer: 4 + i,
          color: gearColors[i],
        ),
      );
    }
    plates.add(const PlateSpec(id: 'lg71_10', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(158, 154), initialAngle: math.pi / 6, layer: 10, color: PlatePalette.softPink));
    plates.add(const PlateSpec(id: 'lg71_11', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(170, 170), layer: 11, color: PlatePalette.warmYellow));
    plates.add(const PlateSpec(id: 'lg71_12', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(146, 146), initialAngle: 0.78, layer: 12, color: PlatePalette.coral));
    plates.add(const PlateSpec(id: 'lg71_13', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(102, 102), layer: 13, color: PlatePalette.skyBlue));

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 71,
      name: 'Abyssal Gear',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 15,
      colorCount: 8,
      rewardCoins: 220,
      seed: 7116,
      keyLockPairs: 3,
      frozenCount: 7,
    );
  }

  /// Level 72: 4-quadrant Celestial Dome + nested prism pyramid. (45 screws, 14 plates)
  static LevelDefinition _l72CelestialDome() {
    const plates = [
      PlateSpec(id: 'lg72_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(244, 244), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg72_1', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 1, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.96, sweepAngle: math.pi * 0.46, arcThickness: 34),
      PlateSpec(id: 'lg72_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 2, color: PlatePalette.lavender, startAngle: -math.pi * 0.46, sweepAngle: math.pi * 0.46, arcThickness: 34),
      PlateSpec(id: 'lg72_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 3, color: PlatePalette.mintGreen, startAngle: math.pi * 0.04, sweepAngle: math.pi * 0.46, arcThickness: 34),
      PlateSpec(id: 'lg72_4', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(242, 242), layer: 4, color: PlatePalette.coral, startAngle: math.pi * 0.54, sweepAngle: math.pi * 0.46, arcThickness: 34),
      PlateSpec(id: 'lg72_5', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(180, 180), layer: 5, color: PlatePalette.warmYellow, startAngle: -math.pi * 0.8, sweepAngle: math.pi * 0.9, arcThickness: 30),
      PlateSpec(id: 'lg72_6', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(180, 180), layer: 6, color: PlatePalette.teal, startAngle: math.pi * 0.2, sweepAngle: math.pi * 0.9, arcThickness: 30),
      PlateSpec(id: 'lg72_7', shape: PlateShapeType.triangle, center: Offset(0, -10), size: Size(184, 174), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg72_8', shape: PlateShapeType.triangle, center: Offset(0, 10), size: Size(184, 174), initialAngle: math.pi, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg72_9', shape: PlateShapeType.roundedRect, center: Offset(0, -48), size: Size(180, 34), layer: 9, color: PlatePalette.lavender),
      PlateSpec(id: 'lg72_10', shape: PlateShapeType.roundedRect, center: Offset(0, 48), size: Size(180, 34), layer: 10, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg72_11', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(156, 156), layer: 11, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg72_12', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(118, 118), layer: 12, color: PlatePalette.coral),
      PlateSpec(id: 'lg72_13', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(164, 34), initialAngle: -0.48, layer: 13, color: PlatePalette.teal),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 72,
      name: 'Celestial Dome',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 15,
      colorCount: 8,
      rewardCoins: 225,
      seed: 7217,
      keyLockPairs: 3,
      frozenCount: 7,
    );
  }

  /// Level 73: Heavy interlocked Titan Forge crosses & anvil bars. (45 screws, 14 plates)
  static LevelDefinition _l73TitanForge() {
    const plates = [
      PlateSpec(id: 'lg73_0', shape: PlateShapeType.roundedRect, center: Offset(0, 0), size: Size(242, 232), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg73_1', shape: PlateShapeType.cross, center: Offset(-44, -44), size: Size(146, 146), layer: 1, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg73_2', shape: PlateShapeType.cross, center: Offset(44, -44), size: Size(146, 146), layer: 2, color: PlatePalette.teal),
      PlateSpec(id: 'lg73_3', shape: PlateShapeType.cross, center: Offset(-44, 44), size: Size(146, 146), layer: 3, color: PlatePalette.lavender),
      PlateSpec(id: 'lg73_4', shape: PlateShapeType.cross, center: Offset(44, 44), size: Size(146, 146), layer: 4, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg73_5', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(192, 186), layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'lg73_6', shape: PlateShapeType.roundedRect, center: Offset(0, -68), size: Size(216, 36), layer: 6, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg73_7', shape: PlateShapeType.roundedRect, center: Offset(0, 68), size: Size(216, 36), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg73_8', shape: PlateShapeType.roundedRect, center: Offset(-68, 0), size: Size(36, 198), layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg73_9', shape: PlateShapeType.roundedRect, center: Offset(68, 0), size: Size(36, 198), layer: 9, color: PlatePalette.teal),
      PlateSpec(id: 'lg73_10', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(164, 164), layer: 10, color: PlatePalette.lavender),
      PlateSpec(id: 'lg73_11', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(168, 168), initialAngle: 0.78, layer: 11, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg73_12', shape: PlateShapeType.arrow, center: Offset(0, 0), size: Size(184, 36), initialAngle: 0.35, layer: 12, color: PlatePalette.coral),
      PlateSpec(id: 'lg73_13', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(102, 98), layer: 13, color: PlatePalette.mintGreen),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 73,
      name: 'Titan Forge',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 15,
      colorCount: 8,
      rewardCoins: 230,
      seed: 7318,
      keyLockPairs: 3,
      frozenCount: 8,
    );
  }

  /// Level 74: Eclipse Sovereign — 16 triplets (48 screws), 15 layers!
  static LevelDefinition _l74EclipseSovereign() {
    const plates = [
      PlateSpec(id: 'lg74_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(246, 246), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg74_1', shape: PlateShapeType.arc, center: Offset(-22, 0), size: Size(220, 220), layer: 1, color: PlatePalette.lavender, startAngle: math.pi * 0.45, sweepAngle: math.pi * 1.1, arcThickness: 32),
      PlateSpec(id: 'lg74_2', shape: PlateShapeType.arc, center: Offset(22, 0), size: Size(220, 220), layer: 2, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.55, sweepAngle: math.pi * 1.1, arcThickness: 32),
      PlateSpec(id: 'lg74_3', shape: PlateShapeType.arc, center: Offset(0, -22), size: Size(216, 216), layer: 3, color: PlatePalette.teal, startAngle: -math.pi * 0.95, sweepAngle: math.pi * 0.9, arcThickness: 30),
      PlateSpec(id: 'lg74_4', shape: PlateShapeType.arc, center: Offset(0, 22), size: Size(216, 216), layer: 4, color: PlatePalette.mintGreen, startAngle: math.pi * 0.05, sweepAngle: math.pi * 0.9, arcThickness: 30),
      PlateSpec(id: 'lg74_5', shape: PlateShapeType.diamond, center: Offset(-46, 0), size: Size(146, 146), layer: 5, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg74_6', shape: PlateShapeType.diamond, center: Offset(46, 0), size: Size(146, 146), layer: 6, color: PlatePalette.coral),
      PlateSpec(id: 'lg74_7', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(182, 178), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg74_8', shape: PlateShapeType.roundedRect, center: Offset(0, -64), size: Size(196, 34), layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg74_9', shape: PlateShapeType.roundedRect, center: Offset(0, 64), size: Size(196, 34), layer: 9, color: PlatePalette.lavender),
      PlateSpec(id: 'lg74_10', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(194, 194), layer: 10, color: PlatePalette.teal),
      PlateSpec(id: 'lg74_11', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(166, 166), initialAngle: 0.78, layer: 11, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg74_12', shape: PlateShapeType.arrow, center: Offset(0, -24), size: Size(178, 34), initialAngle: -0.22, layer: 12, color: PlatePalette.coral),
      PlateSpec(id: 'lg74_13', shape: PlateShapeType.arrow, center: Offset(0, 24), size: Size(178, 34), initialAngle: math.pi - 0.22, layer: 13, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg74_14', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(106, 102), layer: 14, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 74,
      name: 'Eclipse Sovereign',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 16,
      colorCount: 8,
      rewardCoins: 235,
      seed: 7419,
      keyLockPairs: 3,
      frozenCount: 8,
    );
  }

  /// Level 75: ULTIMATE LEGEND FINALE BOSS — All 8 shapes, all 8 colors, 48 screws, 15 layers!
  static LevelDefinition _l75UltimateLegendBoss() {
    const plates = [
      PlateSpec(id: 'lg75_0', shape: PlateShapeType.circle, center: Offset(0, 0), size: Size(248, 248), layer: 0, color: PlatePalette.greyBase),
      PlateSpec(id: 'lg75_1', shape: PlateShapeType.hexagon, center: Offset(0, 0), size: Size(234, 228), layer: 1, color: PlatePalette.lavender),
      PlateSpec(id: 'lg75_2', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(240, 240), layer: 2, color: PlatePalette.skyBlue, startAngle: -math.pi * 0.9, sweepAngle: math.pi * 0.85, arcThickness: 32),
      PlateSpec(id: 'lg75_3', shape: PlateShapeType.arc, center: Offset(0, 0), size: Size(240, 240), layer: 3, color: PlatePalette.teal, startAngle: math.pi * 0.1, sweepAngle: math.pi * 0.85, arcThickness: 32),
      PlateSpec(id: 'lg75_4', shape: PlateShapeType.triangle, center: Offset(0, -18), size: Size(204, 188), layer: 4, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg75_5', shape: PlateShapeType.triangle, center: Offset(0, 18), size: Size(204, 188), initialAngle: math.pi, layer: 5, color: PlatePalette.coral),
      PlateSpec(id: 'lg75_6', shape: PlateShapeType.diamond, center: Offset(0, 0), size: Size(196, 196), layer: 6, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg75_7', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(212, 212), layer: 7, color: PlatePalette.softPink),
      PlateSpec(id: 'lg75_8', shape: PlateShapeType.roundedRect, center: Offset(-58, 0), size: Size(34, 184), initialAngle: -0.15, layer: 8, color: PlatePalette.skyBlue),
      PlateSpec(id: 'lg75_9', shape: PlateShapeType.roundedRect, center: Offset(58, 0), size: Size(34, 184), initialAngle: 0.15, layer: 9, color: PlatePalette.lavender),
      PlateSpec(id: 'lg75_10', shape: PlateShapeType.roundedRect, center: Offset(0, -58), size: Size(184, 34), layer: 10, color: PlatePalette.teal),
      PlateSpec(id: 'lg75_11', shape: PlateShapeType.roundedRect, center: Offset(0, 58), size: Size(184, 34), layer: 11, color: PlatePalette.mintGreen),
      PlateSpec(id: 'lg75_12', shape: PlateShapeType.arrow, center: Offset(0, -18), size: Size(184, 34), initialAngle: 0.45, layer: 12, color: PlatePalette.warmYellow),
      PlateSpec(id: 'lg75_13', shape: PlateShapeType.arrow, center: Offset(0, 18), size: Size(184, 34), initialAngle: -2.69, layer: 13, color: PlatePalette.coral),
      PlateSpec(id: 'lg75_14', shape: PlateShapeType.cross, center: Offset(0, 0), size: Size(134, 134), initialAngle: 0.78, layer: 14, color: PlatePalette.warmYellow),
    ];
    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 75,
      name: 'Ultimate Legend',
      tier: LevelTier.legend,
      plates: plates,
      screwTriplets: 16,
      colorCount: 8,
      rewardCoins: 250,
      seed: 7520,
      keyLockPairs: 3,
      frozenCount: 8,
      isBoss: true,
      mechanicHint: 'Final Legend Boss — Conquer all 8 colors, Keys & Ice!',
    );
  }
}
