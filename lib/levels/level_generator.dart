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

/// Generates handcrafted Easy (1-8), Intermediate (11-20), Advanced (21-35),
/// Expert (36-55), Master (56-75), Legend (76-95), and endless deterministic
/// levels (9-10, 96+) with a strict 3x-color-triplet guarantee.
class LevelGenerator {
  LevelGenerator._();

  static LevelDefinition generate(int levelNumber) {
    if (IntermediateLevels.handles(levelNumber)) {
      return IntermediateLevels.generate(levelNumber);
    }
    if (AdvancedLevels.handles(levelNumber)) {
      return AdvancedLevels.generate(levelNumber);
    }
    if (ExpertLevels.handles(levelNumber)) {
      return ExpertLevels.generate(levelNumber);
    }
    if (MasterLevels.handles(levelNumber)) {
      return MasterLevels.generate(levelNumber);
    }
    if (LegendLevels.handles(levelNumber)) {
      return LegendLevels.generate(levelNumber);
    }

    switch (levelNumber) {
      case 1:
        return _level1Tutorial();
      case 2:
        return _level2SignatureArc();
      case 3:
        return _level3TwinTriangles();
      case 4:
        return _level4DiamondShield();
      case 5:
        return _level5Pinwheel();
      case 6:
        return _level6RoyalCrown();
      case 7:
        return _level7OrbitRings();
      case 8:
        return _level8RocketBlast();
      default:
        return _proceduralLevel(levelNumber);
    }
  }

  /// Level 1: Friendly onboarding (6 screws -> 2 toolboxes: Blue & Purple)
  static LevelDefinition _level1Tutorial() {
    const plates = [
      PlateSpec(
        id: 'p1_base',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 10),
        size: Size(200, 72),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'p1_tri',
        shape: PlateShapeType.triangle,
        center: Offset(-38, -22),
        size: Size(120, 110),
        initialAngle: -0.18,
        layer: 1,
        color: PlatePalette.skyBlue,
      ),
      PlateSpec(
        id: 'p1_bar',
        shape: PlateShapeType.arrow,
        center: Offset(44, -8),
        size: Size(140, 44),
        initialAngle: 0.72,
        layer: 2,
        color: PlatePalette.softPink,
      ),
    ];

    const screws = [
      // Top pink arrow (2 screws)
      ScrewSpec(id: 's1', plateId: 'p1_bar', localOffset: Offset(-36, 0), color: ScrewColor.blue),
      ScrewSpec(id: 's2', plateId: 'p1_bar', localOffset: Offset(22, 0), color: ScrewColor.purple),
      // Middle blue triangle (2 screws)
      ScrewSpec(id: 's3', plateId: 'p1_tri', localOffset: Offset(0, -18), color: ScrewColor.blue),
      ScrewSpec(id: 's4', plateId: 'p1_tri', localOffset: Offset(-22, 26), color: ScrewColor.purple),
      // Base grey bar (2 screws)
      ScrewSpec(id: 's5', plateId: 'p1_base', localOffset: Offset(-68, 4), color: ScrewColor.blue),
      ScrewSpec(id: 's6', plateId: 'p1_base', localOffset: Offset(68, 4), color: ScrewColor.purple),
    ];

    return const LevelDefinition(
      levelNumber: 1,
      name: 'First Twist',
      plates: plates,
      screws: screws,
      rewardCoins: 30,
    );
  }

  /// Level 2: Signature design directly matching the reference screenshots!
  /// Grey curved arc + arrow base, rainbow-segmented lower arc, sky-blue triangle,
  /// diagonal light-blue bar, and top pink pencil/arrow bar. (12 screws -> 4 boxes)
  static LevelDefinition _level2SignatureArc() {
    const plates = [
      // Layer 0: Grey background base arrow + upper grey arc
      PlateSpec(
        id: 'l2_grey_left',
        shape: PlateShapeType.triangle,
        center: Offset(-82, -16),
        size: Size(105, 105),
        initialAngle: -math.pi / 2,
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'l2_grey_arc',
        shape: PlateShapeType.arc,
        center: Offset(-4, -10),
        size: Size(176, 176),
        layer: 0,
        color: PlatePalette.greyBase,
        startAngle: -math.pi * 0.82,
        sweepAngle: math.pi * 0.55,
        arcThickness: 32,
      ),
      PlateSpec(
        id: 'l2_grey_right',
        shape: PlateShapeType.arrow,
        center: Offset(26, 2),
        size: Size(118, 40),
        initialAngle: math.pi + 0.14,
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      // Layer 1: Sky blue triangle at bottom-left
      PlateSpec(
        id: 'l2_blue_tri',
        shape: PlateShapeType.triangle,
        center: Offset(-66, 74),
        size: Size(102, 106),
        initialAngle: -0.25,
        layer: 1,
        color: PlatePalette.skyBlue,
      ),
      // Layer 2: Colorful curved C-arc (mint green / blue / warm yellow feel)
      PlateSpec(
        id: 'l2_curve_arc',
        shape: PlateShapeType.arc,
        center: Offset(-2, 4),
        size: Size(166, 166),
        layer: 2,
        color: PlatePalette.mintGreen,
        startAngle: math.pi * 0.25,
        sweepAngle: math.pi * 0.92,
        arcThickness: 36,
      ),
      // Layer 3: Light blue slanted bar under pink bar
      PlateSpec(
        id: 'l2_blue_bar',
        shape: PlateShapeType.roundedRect,
        center: Offset(16, -2),
        size: Size(116, 36),
        initialAngle: -0.96,
        layer: 3,
        color: PlatePalette.skyBlue,
      ),
      // Layer 4: Top pink pointed bar (3 screws!)
      PlateSpec(
        id: 'l2_pink_arrow',
        shape: PlateShapeType.arrow,
        center: Offset(10, -4),
        size: Size(134, 40),
        initialAngle: 1.72,
        layer: 4,
        color: PlatePalette.softPink,
      ),
    ];

    // 12 screws total: 3 Blue, 3 Purple, 3 Green, 3 Orange (every color is 3x!)
    final screws = <ScrewSpec>[
      // Top pink arrow (3 screws)
      const ScrewSpec(id: 'l2_s1', plateId: 'l2_pink_arrow', localOffset: Offset(-42, 0), color: ScrewColor.purple),
      const ScrewSpec(id: 'l2_s2', plateId: 'l2_pink_arrow', localOffset: Offset(-4, 0), color: ScrewColor.blue),
      const ScrewSpec(id: 'l2_s3', plateId: 'l2_pink_arrow', localOffset: Offset(32, 0), color: ScrewColor.green),

      // Under light-blue slanted bar (2 screws)
      const ScrewSpec(id: 'l2_s4', plateId: 'l2_blue_bar', localOffset: Offset(34, 0), color: ScrewColor.purple),
      const ScrewSpec(id: 'l2_s5', plateId: 'l2_blue_bar', localOffset: Offset(-34, 0), color: ScrewColor.orange),

      // Mint green curved C-arc (4 screws along the arc radius ~65)
      ScrewSpec(
        id: 'l2_s6',
        plateId: 'l2_curve_arc',
        localOffset: Offset(math.cos(math.pi * 1.05) * 65, math.sin(math.pi * 1.05) * 65),
        color: ScrewColor.orange,
      ),
      ScrewSpec(
        id: 'l2_s7',
        plateId: 'l2_curve_arc',
        localOffset: Offset(math.cos(math.pi * 0.80) * 65, math.sin(math.pi * 0.80) * 65),
        color: ScrewColor.blue,
      ),
      ScrewSpec(
        id: 'l2_s8',
        plateId: 'l2_curve_arc',
        localOffset: Offset(math.cos(math.pi * 0.56) * 65, math.sin(math.pi * 0.56) * 65),
        color: ScrewColor.green,
      ),
      ScrewSpec(
        id: 'l2_s9',
        plateId: 'l2_curve_arc',
        localOffset: Offset(math.cos(math.pi * 0.34) * 65, math.sin(math.pi * 0.34) * 65),
        color: ScrewColor.blue,
      ),

      // Bottom-left sky blue triangle (3 screws)
      const ScrewSpec(id: 'l2_s10', plateId: 'l2_blue_tri', localOffset: Offset(-2, -16), color: ScrewColor.purple),
      const ScrewSpec(id: 'l2_s11', plateId: 'l2_blue_tri', localOffset: Offset(-24, 24), color: ScrewColor.green),
      const ScrewSpec(id: 'l2_s12', plateId: 'l2_blue_tri', localOffset: Offset(22, 24), color: ScrewColor.orange),
    ];

    return LevelDefinition(
      levelNumber: 2,
      name: 'Curved Glass',
      plates: plates,
      screws: screws,
      rewardCoins: 40,
    );
  }

  /// Level 3: Twin overlapping triangles & bars (12 screws -> 4 boxes)
  static LevelDefinition _level3TwinTriangles() {
    const plates = [
      PlateSpec(
        id: 'l3_base',
        shape: PlateShapeType.circle,
        center: Offset(0, 0),
        size: Size(210, 210),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'l3_tri1',
        shape: PlateShapeType.triangle,
        center: Offset(-32, -10),
        size: Size(140, 130),
        initialAngle: -0.2,
        layer: 1,
        color: PlatePalette.warmYellow,
      ),
      PlateSpec(
        id: 'l3_tri2',
        shape: PlateShapeType.triangle,
        center: Offset(34, 16),
        size: Size(140, 130),
        initialAngle: math.pi - 0.15,
        layer: 2,
        color: PlatePalette.skyBlue,
      ),
      PlateSpec(
        id: 'l3_bar1',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, -42),
        size: Size(170, 38),
        initialAngle: 0.12,
        layer: 3,
        color: PlatePalette.softPink,
      ),
      PlateSpec(
        id: 'l3_bar2',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 44),
        size: Size(170, 38),
        initialAngle: -0.12,
        layer: 4,
        color: PlatePalette.mintGreen,
      ),
    ];

    const screws = [
      ScrewSpec(id: 'l3_1', plateId: 'l3_bar2', localOffset: Offset(-54, 0), color: ScrewColor.red),
      ScrewSpec(id: 'l3_2', plateId: 'l3_bar2', localOffset: Offset(0, 0), color: ScrewColor.blue),
      ScrewSpec(id: 'l3_3', plateId: 'l3_bar2', localOffset: Offset(54, 0), color: ScrewColor.green),
      ScrewSpec(id: 'l3_4', plateId: 'l3_bar1', localOffset: Offset(-54, 0), color: ScrewColor.orange),
      ScrewSpec(id: 'l3_5', plateId: 'l3_bar1', localOffset: Offset(0, 0), color: ScrewColor.red),
      ScrewSpec(id: 'l3_6', plateId: 'l3_bar1', localOffset: Offset(54, 0), color: ScrewColor.blue),
      ScrewSpec(id: 'l3_7', plateId: 'l3_tri2', localOffset: Offset(0, -24), color: ScrewColor.green),
      ScrewSpec(id: 'l3_8', plateId: 'l3_tri2', localOffset: Offset(-28, 28), color: ScrewColor.orange),
      ScrewSpec(id: 'l3_9', plateId: 'l3_tri2', localOffset: Offset(28, 28), color: ScrewColor.red),
      ScrewSpec(id: 'l3_10', plateId: 'l3_tri1', localOffset: Offset(0, -24), color: ScrewColor.blue),
      ScrewSpec(id: 'l3_11', plateId: 'l3_tri1', localOffset: Offset(-28, 28), color: ScrewColor.green),
      ScrewSpec(id: 'l3_12', plateId: 'l3_tri1', localOffset: Offset(28, 28), color: ScrewColor.orange),
    ];

    return const LevelDefinition(
      levelNumber: 3,
      name: 'Twin Prisms',
      plates: plates,
      screws: screws,
      rewardCoins: 45,
    );
  }

  /// Level 4: Diamond Shield (15 screws -> 5 boxes)
  static LevelDefinition _level4DiamondShield() {
    const plates = [
      PlateSpec(
        id: 'l4_d1',
        shape: PlateShapeType.diamond,
        center: Offset(0, 0),
        size: Size(230, 230),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'l4_left',
        shape: PlateShapeType.roundedRect,
        center: Offset(-46, 0),
        size: Size(44, 150),
        initialAngle: -0.22,
        layer: 1,
        color: PlatePalette.lavender,
      ),
      PlateSpec(
        id: 'l4_right',
        shape: PlateShapeType.roundedRect,
        center: Offset(46, 0),
        size: Size(44, 150),
        initialAngle: 0.22,
        layer: 2,
        color: PlatePalette.teal,
      ),
      PlateSpec(
        id: 'l4_top',
        shape: PlateShapeType.diamond,
        center: Offset(0, -10),
        size: Size(145, 145),
        layer: 3,
        color: PlatePalette.coral,
      ),
      PlateSpec(
        id: 'l4_arrow',
        shape: PlateShapeType.arrow,
        center: Offset(0, 12),
        size: Size(175, 42),
        initialAngle: -0.55,
        layer: 4,
        color: PlatePalette.warmYellow,
      ),
    ];

    const screws = [
      ScrewSpec(id: 'l4_1', plateId: 'l4_arrow', localOffset: Offset(-56, 0), color: ScrewColor.purple),
      ScrewSpec(id: 'l4_2', plateId: 'l4_arrow', localOffset: Offset(-8, 0), color: ScrewColor.blue),
      ScrewSpec(id: 'l4_3', plateId: 'l4_arrow', localOffset: Offset(40, 0), color: ScrewColor.orange),
      ScrewSpec(id: 'l4_4', plateId: 'l4_top', localOffset: Offset(0, -40), color: ScrewColor.green),
      ScrewSpec(id: 'l4_5', plateId: 'l4_top', localOffset: Offset(-40, 0), color: ScrewColor.red),
      ScrewSpec(id: 'l4_6', plateId: 'l4_top', localOffset: Offset(40, 0), color: ScrewColor.purple),
      ScrewSpec(id: 'l4_7', plateId: 'l4_top', localOffset: Offset(0, 40), color: ScrewColor.blue),
      ScrewSpec(id: 'l4_8', plateId: 'l4_right', localOffset: Offset(0, -46), color: ScrewColor.orange),
      ScrewSpec(id: 'l4_9', plateId: 'l4_right', localOffset: Offset(0, 46), color: ScrewColor.green),
      ScrewSpec(id: 'l4_10', plateId: 'l4_left', localOffset: Offset(0, -46), color: ScrewColor.red),
      ScrewSpec(id: 'l4_11', plateId: 'l4_left', localOffset: Offset(0, 46), color: ScrewColor.purple),
      ScrewSpec(id: 'l4_12', plateId: 'l4_d1', localOffset: Offset(0, -82), color: ScrewColor.blue),
      ScrewSpec(id: 'l4_13', plateId: 'l4_d1', localOffset: Offset(-80, 0), color: ScrewColor.orange),
      ScrewSpec(id: 'l4_14', plateId: 'l4_d1', localOffset: Offset(80, 0), color: ScrewColor.green),
      ScrewSpec(id: 'l4_15', plateId: 'l4_d1', localOffset: Offset(0, 82), color: ScrewColor.red),
    ];

    return const LevelDefinition(
      levelNumber: 4,
      name: 'Diamond Shield',
      plates: plates,
      screws: screws,
      rewardCoins: 50,
    );
  }

  /// Level 5: Pinwheel Blades (15 screws -> 5 boxes)
  static LevelDefinition _level5Pinwheel() {
    final plates = <PlateSpec>[
      const PlateSpec(
        id: 'l5_hub',
        shape: PlateShapeType.circle,
        center: Offset(0, 0),
        size: Size(120, 120),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
    ];

    final bladeColors = [
      PlatePalette.skyBlue,
      PlatePalette.mintGreen,
      PlatePalette.softPink,
      PlatePalette.warmYellow,
      PlatePalette.lavender,
    ];

    final screwColors = [
      ScrewColor.blue,
      ScrewColor.green,
      ScrewColor.purple,
      ScrewColor.orange,
      ScrewColor.brown,
    ];

    final screws = <ScrewSpec>[];
    int sid = 1;
    for (int i = 0; i < 5; i++) {
      final a = (i * 2 * math.pi) / 5 - math.pi / 2;
      final cx = math.cos(a) * 52;
      final cy = math.sin(a) * 52;
      final pid = 'l5_blade_$i';
      plates.add(
        PlateSpec(
          id: pid,
          shape: PlateShapeType.arrow,
          center: Offset(cx, cy),
          size: const Size(126, 40),
          initialAngle: a,
          layer: i + 1,
          color: bladeColors[i],
        ),
      );
      screws.add(ScrewSpec(
        id: 'l5_s${sid++}',
        plateId: pid,
        localOffset: const Offset(-34, 0),
        color: screwColors[i % screwColors.length],
      ));
      screws.add(ScrewSpec(
        id: 'l5_s${sid++}',
        plateId: pid,
        localOffset: const Offset(14, 0),
        color: screwColors[(i + 1) % screwColors.length],
      ));
      screws.add(ScrewSpec(
        id: 'l5_s${sid++}',
        plateId: pid,
        localOffset: const Offset(38, 0),
        color: screwColors[(i + 2) % screwColors.length],
      ));
    }

    return LevelDefinition(
      levelNumber: 5,
      name: 'Glass Pinwheel',
      plates: plates,
      screws: screws,
      rewardCoins: 50,
    );
  }

  /// Level 6: Handcrafted Royal Crown (18 screws -> 6 boxes)
  static LevelDefinition _level6RoyalCrown() {
    const plates = [
      PlateSpec(
        id: 'l6_base',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 62),
        size: Size(212, 54),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'l6_left_peak',
        shape: PlateShapeType.triangle,
        center: Offset(-62, -14),
        size: Size(106, 126),
        initialAngle: -0.16,
        layer: 1,
        color: PlatePalette.skyBlue,
      ),
      PlateSpec(
        id: 'l6_right_peak',
        shape: PlateShapeType.triangle,
        center: Offset(62, -14),
        size: Size(106, 126),
        initialAngle: 0.16,
        layer: 2,
        color: PlatePalette.mintGreen,
      ),
      PlateSpec(
        id: 'l6_center_peak',
        shape: PlateShapeType.triangle,
        center: Offset(0, -34),
        size: Size(124, 140),
        layer: 3,
        color: PlatePalette.warmYellow,
      ),
      PlateSpec(
        id: 'l6_band',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 34),
        size: Size(194, 38),
        layer: 4,
        color: PlatePalette.softPink,
      ),
      PlateSpec(
        id: 'l6_jewel',
        shape: PlateShapeType.diamond,
        center: Offset(0, 4),
        size: Size(104, 104),
        layer: 5,
        color: PlatePalette.lavender,
      ),
    ];

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 6,
      name: 'Royal Crown',
      tier: LevelTier.easy,
      plates: plates,
      screwTriplets: 6,
      colorCount: 5,
      rewardCoins: 55,
      seed: 606,
    );
  }

  /// Level 7: Orbit Rings (18 screws -> 6 boxes)
  static LevelDefinition _level7OrbitRings() {
    final plates = [
      const PlateSpec(
        id: 'l7_outer1',
        shape: PlateShapeType.arc,
        center: Offset(0, 0),
        size: Size(236, 236),
        layer: 0,
        color: PlatePalette.greyBase,
        startAngle: 0,
        sweepAngle: math.pi * 1.15,
        arcThickness: 36,
      ),
      const PlateSpec(
        id: 'l7_outer2',
        shape: PlateShapeType.arc,
        center: Offset(0, 0),
        size: Size(236, 236),
        layer: 1,
        color: PlatePalette.skyBlue,
        startAngle: math.pi * 0.95,
        sweepAngle: math.pi * 1.15,
        arcThickness: 36,
      ),
      const PlateSpec(
        id: 'l7_inner1',
        shape: PlateShapeType.arc,
        center: Offset(0, 0),
        size: Size(156, 156),
        layer: 2,
        color: PlatePalette.mintGreen,
        startAngle: -math.pi * 0.4,
        sweepAngle: math.pi * 1.2,
        arcThickness: 34,
      ),
      const PlateSpec(
        id: 'l7_inner2',
        shape: PlateShapeType.arc,
        center: Offset(0, 0),
        size: Size(156, 156),
        layer: 3,
        color: PlatePalette.softPink,
        startAngle: math.pi * 0.6,
        sweepAngle: math.pi * 1.1,
        arcThickness: 34,
      ),
      const PlateSpec(
        id: 'l7_bar',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 0),
        size: Size(200, 40),
        initialAngle: -0.45,
        layer: 4,
        color: PlatePalette.warmYellow,
      ),
      const PlateSpec(
        id: 'l7_tri',
        shape: PlateShapeType.triangle,
        center: Offset(0, 0),
        size: Size(108, 100),
        layer: 5,
        color: PlatePalette.lavender,
      ),
    ];

    final palette = [
      ScrewColor.blue,
      ScrewColor.purple,
      ScrewColor.green,
      ScrewColor.orange,
      ScrewColor.red,
      ScrewColor.cyan,
    ];
    final colorPool = <ScrewColor>[
      for (final c in palette) ...[c, c, c],
    ];
    colorPool.shuffle(math.Random(707));

    int idx = 0;
    ScrewColor nextColor() => colorPool[idx++ % colorPool.length];

    Offset arcPt(double r, double a) => Offset(math.cos(a) * r, math.sin(a) * r);

    final screws = <ScrewSpec>[
      // Top triangle (3)
      ScrewSpec(id: 'l7_1', plateId: 'l7_tri', localOffset: const Offset(0, -22), color: nextColor()),
      ScrewSpec(id: 'l7_2', plateId: 'l7_tri', localOffset: const Offset(-24, 22), color: nextColor()),
      ScrewSpec(id: 'l7_3', plateId: 'l7_tri', localOffset: const Offset(24, 22), color: nextColor()),
      // Yellow bar (3)
      ScrewSpec(id: 'l7_4', plateId: 'l7_bar', localOffset: const Offset(-68, 0), color: nextColor()),
      ScrewSpec(id: 'l7_5', plateId: 'l7_bar', localOffset: const Offset(0, 0), color: nextColor()),
      ScrewSpec(id: 'l7_6', plateId: 'l7_bar', localOffset: const Offset(68, 0), color: nextColor()),
      // Inner arc 2 (3)
      ScrewSpec(id: 'l7_7', plateId: 'l7_inner2', localOffset: arcPt(61, math.pi * 0.78), color: nextColor()),
      ScrewSpec(id: 'l7_8', plateId: 'l7_inner2', localOffset: arcPt(61, math.pi * 1.15), color: nextColor()),
      ScrewSpec(id: 'l7_9', plateId: 'l7_inner2', localOffset: arcPt(61, math.pi * 1.52), color: nextColor()),
      // Inner arc 1 (3)
      ScrewSpec(id: 'l7_10', plateId: 'l7_inner1', localOffset: arcPt(61, -math.pi * 0.22), color: nextColor()),
      ScrewSpec(id: 'l7_11', plateId: 'l7_inner1', localOffset: arcPt(61, math.pi * 0.20), color: nextColor()),
      ScrewSpec(id: 'l7_12', plateId: 'l7_inner1', localOffset: arcPt(61, math.pi * 0.62), color: nextColor()),
      // Outer arc 2 (3)
      ScrewSpec(id: 'l7_13', plateId: 'l7_outer2', localOffset: arcPt(100, math.pi * 1.12), color: nextColor()),
      ScrewSpec(id: 'l7_14', plateId: 'l7_outer2', localOffset: arcPt(100, math.pi * 1.52), color: nextColor()),
      ScrewSpec(id: 'l7_15', plateId: 'l7_outer2', localOffset: arcPt(100, math.pi * 1.92), color: nextColor()),
      // Outer arc 1 (3)
      ScrewSpec(id: 'l7_16', plateId: 'l7_outer1', localOffset: arcPt(100, math.pi * 0.18), color: nextColor()),
      ScrewSpec(id: 'l7_17', plateId: 'l7_outer1', localOffset: arcPt(100, math.pi * 0.56), color: nextColor()),
      ScrewSpec(id: 'l7_18', plateId: 'l7_outer1', localOffset: arcPt(100, math.pi * 0.94), color: nextColor()),
    ];

    return LevelDefinition(
      levelNumber: 7,
      name: 'Orbit Rings',
      plates: plates,
      screws: screws,
      rewardCoins: 60,
    );
  }

  /// Level 8: Handcrafted Rocket Vault (18 screws -> 6 boxes)
  static LevelDefinition _level8RocketBlast() {
    const plates = [
      PlateSpec(
        id: 'l8_body',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 12),
        size: Size(108, 184),
        layer: 0,
        color: PlatePalette.greyBase,
      ),
      PlateSpec(
        id: 'l8_fin_l',
        shape: PlateShapeType.triangle,
        center: Offset(-68, 56),
        size: Size(96, 102),
        initialAngle: -0.45,
        layer: 1,
        color: PlatePalette.coral,
      ),
      PlateSpec(
        id: 'l8_fin_r',
        shape: PlateShapeType.triangle,
        center: Offset(68, 56),
        size: Size(96, 102),
        initialAngle: 0.45,
        layer: 2,
        color: PlatePalette.coral,
      ),
      PlateSpec(
        id: 'l8_nose',
        shape: PlateShapeType.triangle,
        center: Offset(0, -86),
        size: Size(118, 96),
        layer: 3,
        color: PlatePalette.warmYellow,
      ),
      PlateSpec(
        id: 'l8_ring',
        shape: PlateShapeType.circle,
        center: Offset(0, -10),
        size: Size(106, 106),
        layer: 4,
        color: PlatePalette.skyBlue,
      ),
      PlateSpec(
        id: 'l8_strap',
        shape: PlateShapeType.roundedRect,
        center: Offset(0, 46),
        size: Size(164, 36),
        layer: 5,
        color: PlatePalette.mintGreen,
      ),
      PlateSpec(
        id: 'l8_boost',
        shape: PlateShapeType.arrow,
        center: Offset(0, -12),
        size: Size(144, 36),
        initialAngle: -math.pi / 2,
        layer: 6,
        color: PlatePalette.softPink,
      ),
    ];

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: 8,
      name: 'Rocket Vault',
      tier: LevelTier.easy,
      plates: plates,
      screwTriplets: 6,
      colorCount: 5,
      rewardCoins: 60,
      seed: 808,
    );
  }

  /// Tier-aware deterministic levels for 9-35 (Easy/Medium/Hard) and 76+ (Endless Legend).
  static LevelDefinition _proceduralLevel(int levelNumber) {
    final tier = LevelTierInfo.forLevel(levelNumber);

    int triplets;
    int colorCount;
    int plateCount;
    int keyLockPairs = 0;
    int frozenCount = 0;
    bool includeAdvancedShapes = false;
    bool isBoss = false;
    int rewardCoins;

    switch (tier) {
      case LevelTier.easy:
        triplets = 5 + (levelNumber == 10 ? 1 : 0);
        colorCount = 5;
        plateCount = 6;
        rewardCoins = 60 + (levelNumber - 8) * 5;
        break;

      case LevelTier.medium:
        final offset = levelNumber - 11; // 0..9
        triplets = 6 + (offset ~/ 4); // 6..8
        colorCount = offset < 5 ? 5 : 6;
        plateCount = 7 + (offset % 2);
        rewardCoins = 65 + offset * 3;
        break;

      case LevelTier.hard:
        final offset = levelNumber - 21; // 0..14
        triplets = 7 + (offset ~/ 5); // 7..9
        colorCount = 6;
        plateCount = 8 + (offset % 3); // 8..10
        includeAdvancedShapes = true;
        isBoss = levelNumber == 35;
        rewardCoins = 80 + offset * 2 + (isBoss ? 25 : 0);
        break;

      case LevelTier.expert:
        // Handled by ExpertLevels (36-55), fallback kept for safety
        triplets = 10;
        colorCount = 7;
        plateCount = 10;
        includeAdvancedShapes = true;
        rewardCoins = 125;
        break;

      case LevelTier.master:
        // Handled by MasterLevels (56-75), fallback kept for safety
        triplets = 11;
        colorCount = 7;
        plateCount = 10;
        keyLockPairs = 2;
        includeAdvancedShapes = true;
        rewardCoins = 140;
        break;

      case LevelTier.legend:
        // Endless Legend scaling for 96+
        final offset = math.max(0, levelNumber - 96);
        triplets = (13 + (offset % 4)).clamp(13, 16); // 39..48 screws
        colorCount = (offset % 3 == 0) ? 7 : 8;
        plateCount = 12 + (offset % 3); // 12..14
        keyLockPairs = 2 + (offset % 2); // 2..3
        frozenCount = 5 + (offset % 4); // 5..8
        includeAdvancedShapes = true;
        isBoss = levelNumber % 10 == 0 || levelNumber % 10 == 5;
        rewardCoins = (200 + (offset % 6) * 10 + (isBoss ? 40 : 0)).clamp(200, 300);
        break;
    }

    final easyMedHardNames = [
      'Crystal Maze',
      'Neon Bolts',
      'Prism Lock',
      'Glass Cascade',
      'Hyper Twist',
      'Royal Vault',
      'Sky Gears',
      'Cobalt Spire',
      'Emerald Cross',
      'Ruby Lattice',
    ];
    final endlessLegendNames = [
      'Astral Vault',
      'Mythic Core',
      'Infinity Forge',
      'Sovereign Ring',
      'Glacier Crown',
      'Nebula Lock',
      'Eternal Prism',
      'Titan Sanctum',
    ];

    final name = tier == LevelTier.legend
        ? endlessLegendNames[levelNumber % endlessLegendNames.length]
        : easyMedHardNames[levelNumber % easyMedHardNames.length];

    return _buildPatternLevel(
      levelNumber: levelNumber,
      name: name,
      tier: tier,
      seed: levelNumber * 1337 + 91,
      plateCount: plateCount,
      screwTriplets: triplets,
      colorCount: colorCount,
      rewardCoins: rewardCoins,
      includeAdvancedShapes: includeAdvancedShapes,
      keyLockPairs: keyLockPairs,
      frozenCount: frozenCount,
      isBoss: isBoss,
    );
  }

  static LevelDefinition _buildPatternLevel({
    required int levelNumber,
    required String name,
    required LevelTier tier,
    required int seed,
    required int plateCount,
    required int screwTriplets,
    required int colorCount,
    required int rewardCoins,
    bool includeAdvancedShapes = false,
    int keyLockPairs = 0,
    int frozenCount = 0,
    bool isBoss = false,
  }) {
    final rng = math.Random(seed);
    final plateColors = [
      PlatePalette.greyBase,
      PlatePalette.skyBlue,
      PlatePalette.mintGreen,
      PlatePalette.softPink,
      PlatePalette.warmYellow,
      PlatePalette.lavender,
      PlatePalette.coral,
      PlatePalette.teal,
    ];

    final shapes = [
      PlateShapeType.roundedRect,
      PlateShapeType.triangle,
      PlateShapeType.arrow,
      PlateShapeType.arc,
      PlateShapeType.diamond,
      if (includeAdvancedShapes) PlateShapeType.hexagon,
      if (includeAdvancedShapes) PlateShapeType.cross,
    ];

    final totalScrews = screwTriplets * 3;
    final effectivePlateCount = math.max(plateCount, (totalScrews / 3.4).ceil());

    final plates = <PlateSpec>[];
    for (int i = 0; i < effectivePlateCount; i++) {
      final shape = i == 0
          ? (includeAdvancedShapes ? PlateShapeType.hexagon : PlateShapeType.roundedRect)
          : shapes[(i + rng.nextInt(shapes.length)) % shapes.length];
      final angle = i == 0 ? 0.0 : (rng.nextDouble() - 0.5) * 1.8;
      final cx = i == 0 ? 0.0 : (rng.nextDouble() - 0.5) * 104;
      final cy = i == 0 ? 8.0 : (rng.nextDouble() - 0.5) * 116;

      Size sz;
      switch (shape) {
        case PlateShapeType.roundedRect:
          sz = i == 0 ? const Size(220, 110) : Size(138 + rng.nextDouble() * 44, 38);
          break;
        case PlateShapeType.arrow:
          sz = Size(134 + rng.nextDouble() * 34, 38);
          break;
        case PlateShapeType.triangle:
          sz = const Size(118, 112);
          break;
        case PlateShapeType.diamond:
          sz = const Size(128, 128);
          break;
        case PlateShapeType.arc:
          sz = const Size(182, 182);
          break;
        case PlateShapeType.circle:
          sz = const Size(126, 126);
          break;
        case PlateShapeType.hexagon:
          sz = i == 0 ? const Size(230, 224) : const Size(134, 130);
          break;
        case PlateShapeType.cross:
          sz = const Size(156, 156);
          break;
        case PlateShapeType.ring:
          sz = const Size(192, 192);
          break;
        case PlateShapeType.petal:
          sz = const Size(64, 106);
          break;
        case PlateShapeType.pillBar:
          sz = Size(148 + rng.nextDouble() * 44, 32);
          break;
        case PlateShapeType.flower:
          sz = const Size(104, 104);
          break;
        case PlateShapeType.trapezoid:
          sz = const Size(164, 112);
          break;
        case PlateShapeType.crescent:
          sz = const Size(136, 56);
          break;
      }

      plates.add(
        PlateSpec(
          id: 'p_${levelNumber}_$i',
          shape: shape,
          center: Offset(cx, cy),
          size: sz,
          initialAngle: angle,
          layer: i,
          color: plateColors[i % plateColors.length],
          startAngle: rng.nextDouble() * math.pi,
          sweepAngle: math.pi * 0.92,
          arcThickness: 34,
        ),
      );
    }

    return LevelBuilderHelpers.buildFromBlueprint(
      levelNumber: levelNumber,
      name: name,
      tier: tier,
      plates: plates,
      screwTriplets: screwTriplets,
      colorCount: colorCount,
      rewardCoins: rewardCoins,
      seed: seed + 17,
      keyLockPairs: keyLockPairs,
      frozenCount: frozenCount,
      isBoss: isBoss,
    );
  }
}
