import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum PlateShapeType {
  roundedRect,
  triangle,
  arc,
  arrow,
  circle,
  diamond,
  hexagon,
  cross,
  ring,
  petal,
  pillBar,
  flower,
  trapezoid,
  crescent,
}

/// Visual finish for a plate (translucent glass, warm wood, royal gold, or brushed steel).
enum PlateMaterial {
  acrylicGlass,
  woodPlank,
  royalGold,
  brushedSteel,
}

/// 6 Progression difficulty tiers spanning all 500 campaign levels (1–500).
enum LevelTier {
  easy,
  medium,
  hard,
  expert,
  master,
  legend,
}

extension LevelTierInfo on LevelTier {
  /// Total structured campaign levels managed by OnScrewNuts.
  static const int maxCampaignLevel = 500;

  /// Number of levels per quick-navigation chapter page when jumping.
  static const int chapterPageSize = 50;

  /// Total 50-level chapter pages (1..50 through 451..500).
  static const int totalChapters = maxCampaignLevel ~/ chapterPageSize;

  /// Title-case display name shown on Vertical Levels cards (matches UI design).
  String get displayTitle {
    switch (this) {
      case LevelTier.easy:
        return 'Beginner';
      case LevelTier.medium:
        return 'Intermediate';
      case LevelTier.hard:
        return 'Advanced';
      case LevelTier.expert:
        return 'Expert';
      case LevelTier.master:
        return 'Master';
      case LevelTier.legend:
        return 'Legend';
    }
  }

  /// Uppercase badge label used in compact HUD pills and dialogs.
  String get label => displayTitle.toUpperCase();

  String get tagline {
    switch (this) {
      case LevelTier.easy:
        return 'Learn the basics & glass physics';
      case LevelTier.medium:
        return 'Artistic bottles, lotus & wood puzzles';
      case LevelTier.hard:
        return 'Mandala, dreamcatcher & royal gold vaults';
      case LevelTier.expert:
        return 'Festive diyas, rangoli & monuments';
      case LevelTier.master:
        return 'Brushed steel-on-wood silhouettes & key locks';
      case LevelTier.legend:
        return 'Ice seals, multi-key chains & 8-color bosses';
    }
  }

  int get startLevel {
    switch (this) {
      case LevelTier.easy:
        return 1;
      case LevelTier.medium:
        return 51;
      case LevelTier.hard:
        return 121;
      case LevelTier.expert:
        return 221;
      case LevelTier.master:
        return 321;
      case LevelTier.legend:
        return 421;
    }
  }

  /// Last campaign level for this tier (50 + 70 + 100 + 100 + 100 + 80 = 500).
  int get endLevel {
    switch (this) {
      case LevelTier.easy:
        return 50;
      case LevelTier.medium:
        return 120;
      case LevelTier.hard:
        return 220;
      case LevelTier.expert:
        return 320;
      case LevelTier.master:
        return 420;
      case LevelTier.legend:
        return 500;
    }
  }

  int get totalLevels => endLevel - startLevel + 1;

  String get rangeLabel => '$startLevel – $endLevel';

  /// Bright top facet color (used for 3D Hexagon Gem & tier header gradient).
  Color get topColor {
    switch (this) {
      case LevelTier.easy:
        return const Color(0xFF3CD46D); // Emerald Green
      case LevelTier.medium:
        return const Color(0xFF3CB5F8); // Sky Blue
      case LevelTier.hard:
        return const Color(0xFFA855F7); // Royal Purple
      case LevelTier.expert:
        return const Color(0xFF9AA4B2); // Silver / Platinum
      case LevelTier.master:
        return const Color(0xFFF6B922); // Golden Amber
      case LevelTier.legend:
        return const Color(0xFFF43F63); // Ruby Crimson
    }
  }

  /// Deep bottom bevel color (used for 3D Hexagon Gem & tier header gradient).
  Color get bottomColor {
    switch (this) {
      case LevelTier.easy:
        return const Color(0xFF159A43);
      case LevelTier.medium:
        return const Color(0xFF0E74C9);
      case LevelTier.hard:
        return const Color(0xFF6D28D9);
      case LevelTier.expert:
        return const Color(0xFF5D6678);
      case LevelTier.master:
        return const Color(0xFFC27400);
      case LevelTier.legend:
        return const Color(0xFFC81038);
    }
  }

  /// Light highlight color for the top gem facet & accents.
  Color get accentColor {
    switch (this) {
      case LevelTier.easy:
        return const Color(0xFF8FF5AE);
      case LevelTier.medium:
        return const Color(0xFF9AE2FF);
      case LevelTier.hard:
        return const Color(0xFFD9AEFF);
      case LevelTier.expert:
        return const Color(0xFFE2E8F0);
      case LevelTier.master:
        return const Color(0xFFFFEA8A);
      case LevelTier.legend:
        return const Color(0xFFFFA3B5);
    }
  }

  IconData get icon {
    switch (this) {
      case LevelTier.easy:
        return Icons.eco_rounded;
      case LevelTier.medium:
        return Icons.bolt_rounded;
      case LevelTier.hard:
        return Icons.local_fire_department_rounded;
      case LevelTier.expert:
        return Icons.auto_awesome_rounded;
      case LevelTier.master:
        return Icons.workspace_premium_rounded;
      case LevelTier.legend:
        return Icons.military_tech_rounded;
    }
  }

  /// Fair 3-star peak waiting-hole allowance tuned by difficulty tier.
  int get threeStarMaxWaiting {
    switch (this) {
      case LevelTier.easy:
      case LevelTier.medium:
        return 2;
      case LevelTier.hard:
      case LevelTier.expert:
      case LevelTier.master:
        return 3;
      case LevelTier.legend:
        return 4;
    }
  }

  /// Coin cost to unlock a single locked level in this tier.
  int get singleLevelUnlockCoins {
    switch (this) {
      case LevelTier.easy:
        return 100;
      case LevelTier.medium:
        return 150;
      case LevelTier.hard:
        return 200;
      case LevelTier.expert:
        return 250;
      case LevelTier.master:
        return 300;
      case LevelTier.legend:
        return 400;
    }
  }

  /// Coin cost to unlock all levels in this tier at once.
  int get fullTierUnlockCoins {
    switch (this) {
      case LevelTier.easy:
        return 400;
      case LevelTier.medium:
        return 600;
      case LevelTier.hard:
        return 900;
      case LevelTier.expert:
        return 1000;
      case LevelTier.master:
        return 1200;
      case LevelTier.legend:
        return 1800;
    }
  }

  /// Bonus coins awarded when clearing the final level of this tier.
  int get tierCompletionBonus {
    switch (this) {
      case LevelTier.easy:
        return 150;
      case LevelTier.medium:
        return 250;
      case LevelTier.hard:
        return 350;
      case LevelTier.expert:
        return 500;
      case LevelTier.master:
        return 750;
      case LevelTier.legend:
        return 1500;
    }
  }

  static bool isBossLevel(int levelNumber) =>
      levelNumber == 25 ||
      levelNumber == 50 ||
      levelNumber == 85 ||
      levelNumber == 120 ||
      levelNumber == 170 ||
      levelNumber == 220 ||
      levelNumber == 270 ||
      levelNumber == 320 ||
      levelNumber == 370 ||
      levelNumber == 420 ||
      levelNumber == 460 ||
      levelNumber == 500 ||
      (levelNumber >= 100 && levelNumber % 50 == 0);

  /// Major 50-level campaign milestones (50, 100, 150, ..., 500).
  static bool isMilestone50(int levelNumber) =>
      levelNumber >= 50 && levelNumber <= maxCampaignLevel && levelNumber % 50 == 0;

  /// 0-based 50-level chapter index (0 = 1..50, ..., 9 = 451..500).
  static int chapterIndexFor(int levelNumber) =>
      ((levelNumber.clamp(1, maxCampaignLevel) - 1) ~/ chapterPageSize);

  static int unlockCoinCostForLevel(int levelNumber) {
    final base = forLevel(levelNumber).singleLevelUnlockCoins;
    return isBossLevel(levelNumber) ? base + 100 : base;
  }

  static LevelTier forLevel(int levelNumber) {
    if (levelNumber <= 50) return LevelTier.easy;
    if (levelNumber <= 120) return LevelTier.medium;
    if (levelNumber <= 220) return LevelTier.hard;
    if (levelNumber <= 320) return LevelTier.expert;
    if (levelNumber <= 420) return LevelTier.master;
    return LevelTier.legend;
  }

  static bool isTierEndLevel(int levelNumber) =>
      levelNumber == 50 ||
      levelNumber == 120 ||
      levelNumber == 220 ||
      levelNumber == 320 ||
      levelNumber == 420 ||
      levelNumber == 500;
}

enum PlatePhysicsState {
  fixed,
  swinging,
  falling,
  smashed,
  removed,
}

enum ScrewState {
  pinned,
  unscrewing,
  waitingHole,
  collected,
  cleared,
}

enum BoosterType {
  drill,
  hammer,
  broom,
}

enum LevelStatus {
  playing,
  won,
  lost,
}

extension BoosterInfo on BoosterType {
  String get title {
    switch (this) {
      case BoosterType.drill:
        return 'DRILL';
      case BoosterType.hammer:
        return 'HAMMER';
      case BoosterType.broom:
        return 'BROOM';
    }
  }

  String get subtitle {
    switch (this) {
      case BoosterType.drill:
        return 'Add a hole';
      case BoosterType.hammer:
        return 'Break a glass';
      case BoosterType.broom:
        return 'Clear waiting holes';
    }
  }

  int get coinCost => 100;
}

/// Immutable specification for a plate in a level definition (normalized coordinates in [-1, 1]).
class PlateSpec {
  final String id;
  final PlateShapeType shape;
  final Offset center; // normalized to board space (0, 0 is center; width/height ~ 320 logical units)
  final Size size;
  final double initialAngle;
  final int layer;
  final Color color;
  final PlateMaterial material;
  final double startAngle; // used for arc
  final double sweepAngle; // used for arc
  final double arcThickness; // used for arc & ring

  const PlateSpec({
    required this.id,
    required this.shape,
    required this.center,
    required this.size,
    this.initialAngle = 0.0,
    required this.layer,
    required this.color,
    this.material = PlateMaterial.acrylicGlass,
    this.startAngle = 0.0,
    this.sweepAngle = math.pi,
    this.arcThickness = 36.0,
  });
}

/// Immutable specification for a screw pinned onto a plate.
class ScrewSpec {
  final String id;
  final String plateId;
  final Offset localOffset; // offset in plate's unrotated local coordinates
  final ScrewColor color;

  /// Legend mechanic: frozen screw requires 1 extra tap (when unblocked) to crack its ice seal.
  final bool isFrozen;

  /// Master & Legend mechanic: golden key screw that unlocks paired padlock screw(s).
  final bool isKey;

  /// Master & Legend mechanic: locked until the screw with this ID is removed.
  final String? lockedByScrewId;

  const ScrewSpec({
    required this.id,
    required this.plateId,
    required this.localOffset,
    required this.color,
    this.isFrozen = false,
    this.isKey = false,
    this.lockedByScrewId,
  });
}

/// Complete definition of a playable level.
class LevelDefinition {
  final int levelNumber;
  final String name;
  final List<PlateSpec> plates;
  final List<ScrewSpec> screws;
  final int rewardCoins;
  final LevelTier? explicitTier;
  final bool isBoss;
  final String? mechanicHint;

  const LevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.plates,
    required this.screws,
    this.rewardCoins = 40,
    LevelTier? tier,
    this.isBoss = false,
    this.mechanicHint,
  }) : explicitTier = tier;

  LevelTier get tier => explicitTier ?? LevelTierInfo.forLevel(levelNumber);
}

/// Mutable runtime glass plate with 2D rigid-body pendulum & gravity physics.
class GlassPlate {
  final PlateSpec spec;
  Offset position;
  double angle;
  Offset velocity;
  double angularVelocity;
  PlatePhysicsState state;

  /// When swinging around 1 remaining screw, stores the world anchor & local pivot.
  Offset? pivotWorld;
  Offset? pivotLocal;
  double restPendulumAngle;

  /// Visual highlight / smash fade.
  double opacity;

  GlassPlate({required this.spec})
      : position = spec.center,
        angle = spec.initialAngle,
        velocity = Offset.zero,
        angularVelocity = 0.0,
        state = PlatePhysicsState.fixed,
        restPendulumAngle = spec.initialAngle,
        opacity = 1.0;

  bool get isActive =>
      state == PlatePhysicsState.fixed || state == PlatePhysicsState.swinging;

  /// Converts a local point on the plate to board world coordinates.
  Offset localToWorld(Offset local) {
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    return Offset(
      position.dx + local.dx * cosA - local.dy * sinA,
      position.dy + local.dx * sinA + local.dy * cosA,
    );
  }

  /// Converts a board world point into this plate's unrotated local coordinates.
  Offset worldToLocal(Offset world) {
    final dx = world.dx - position.dx;
    final dy = world.dy - position.dy;
    final cosA = math.cos(-angle);
    final sinA = math.sin(-angle);
    return Offset(
      dx * cosA - dy * sinA,
      dx * sinA + dy * cosA,
    );
  }

  /// Exact geometric hit-test (used both for Hammer tap and upper-layer occlusion check).
  bool containsWorldPoint(Offset worldPoint, {double margin = 0.0}) {
    if (!isActive) return false;
    final local = worldToLocal(worldPoint);
    final hw = spec.size.width / 2 + margin;
    final hh = spec.size.height / 2 + margin;

    switch (spec.shape) {
      case PlateShapeType.roundedRect:
        return local.dx.abs() <= hw && local.dy.abs() <= hh;

      case PlateShapeType.circle:
        final r = math.min(spec.size.width, spec.size.height) / 2 + margin;
        return local.distance <= r;

      case PlateShapeType.diamond:
        if (hw <= 0 || hh <= 0) return false;
        return (local.dx.abs() / hw) + (local.dy.abs() / hh) <= 1.0;

      case PlateShapeType.triangle:
        // Isosceles triangle pointing UP: top (0, -hh), bottomLeft (-hw, hh), bottomRight (hw, hh)
        final p1 = Offset(0, -hh);
        final p2 = Offset(-hw, hh);
        final p3 = Offset(hw, hh);
        return _pointInTriangle(local, p1, p2, p3);

      case PlateShapeType.arrow:
        // Pointed pencil/bar pointing RIGHT (or rotated by initialAngle):
        // Shaft: [-hw, hw*0.4] x [-hh, hh], Tip triangle: (hw*0.4, -hh), (hw, 0), (hw*0.4, hh)
        if (local.dx >= -hw && local.dx <= hw * 0.4 && local.dy.abs() <= hh) {
          return true;
        }
        return _pointInTriangle(
          local,
          Offset(hw * 0.4, -hh),
          Offset(hw, 0),
          Offset(hw * 0.4, hh),
        );

      case PlateShapeType.arc:
        final outerR = math.min(spec.size.width, spec.size.height) / 2 + margin;
        final innerR = math.max(4.0, outerR - spec.arcThickness - margin * 2);
        final dist = local.distance;
        if (dist < innerR || dist > outerR) return false;
        final ptAngle = math.atan2(local.dy, local.dx);
        return _angleInSweep(ptAngle, spec.startAngle, spec.sweepAngle);

      case PlateShapeType.hexagon:
        if (hw <= 0 || hh <= 0) return false;
        final verts = List<Offset>.generate(6, (i) {
          final a = i * math.pi / 3 - math.pi / 2;
          return Offset(math.cos(a) * hw, math.sin(a) * hh);
        });
        return _pointInConvexPolygon(local, verts);

      case PlateShapeType.cross:
        final armW = spec.size.width * 0.21 + margin;
        final armH = spec.size.height * 0.21 + margin;
        final inHorizontal = local.dx.abs() <= hw && local.dy.abs() <= armH;
        final inVertical = local.dx.abs() <= armW && local.dy.abs() <= hh;
        return inHorizontal || inVertical;

      case PlateShapeType.ring:
        final outerR = math.min(spec.size.width, spec.size.height) / 2 + margin;
        final innerR = math.max(6.0, outerR - spec.arcThickness - margin * 2);
        final dist = local.distance;
        return dist >= innerR && dist <= outerR;

      case PlateShapeType.petal:
        // Soft teardrop/lotus petal oriented along vertical axis [-hh..hh]
        if (hw <= 0 || hh <= 0) return false;
        final nx = local.dx / hw;
        final ny = local.dy / hh;
        return (nx * nx + ny * ny) <= 1.0;

      case PlateShapeType.pillBar:
        // Stadium / capsule plank: rectangle + circular end caps
        if (hw >= hh) {
          final capR = hh;
          final bodyHalf = math.max(0.0, hw - capR);
          final clampedX = local.dx.clamp(-bodyHalf, bodyHalf);
          final dx = local.dx - clampedX;
          return dx * dx + local.dy * local.dy <= capR * capR;
        } else {
          final capR = hw;
          final bodyHalf = math.max(0.0, hh - capR);
          final clampedY = local.dy.clamp(-bodyHalf, bodyHalf);
          final dy = local.dy - clampedY;
          return local.dx * local.dx + dy * dy <= capR * capR;
        }

      case PlateShapeType.flower:
        // 5-petal scalloped blossom: center core + 5 rounded petal lobes
        final baseR = math.min(spec.size.width, spec.size.height) / 2;
        if (local.distance <= baseR * 0.56 + margin) return true;
        final lobeCenterR = baseR * 0.52;
        final lobeR = baseR * 0.48 + margin;
        for (int i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5 - math.pi / 2;
          final lobeCenter = Offset(math.cos(a) * lobeCenterR, math.sin(a) * lobeCenterR);
          if ((local - lobeCenter).distance <= lobeR) return true;
        }
        return false;

      case PlateShapeType.trapezoid:
        // Tapered bouquet cone / dress / monument pier (wider top, narrower bottom)
        final topHalf = hw;
        final botHalf = hw * 0.42;
        final verts = [
          Offset(-topHalf, -hh),
          Offset(topHalf, -hh),
          Offset(botHalf, hh),
          Offset(-botHalf, hh),
        ];
        return _pointInConvexPolygon(local, verts);

      case PlateShapeType.crescent:
        // Sweeping curved palm frond / warrior plume / curved steel blade
        if (hw <= 0 || hh <= 0) return false;
        if (local.dx.abs() > hw) return false;
        // Center spine arcs upward along y = -hh * 0.32 * (1 - (dx/hw)^2)
        final nx = local.dx / hw;
        final archY = -hh * 0.34 * (1.0 - nx * nx);
        final halfThick = hh * 0.56 * math.sqrt(math.max(0.0, 1.0 - nx * nx * 0.92));
        return (local.dy - archY).abs() <= halfThick + margin;
    }
  }

  static bool _pointInConvexPolygon(Offset p, List<Offset> verts) {
    bool hasNeg = false;
    bool hasPos = false;
    for (int i = 0; i < verts.length; i++) {
      final a = verts[i];
      final b = verts[(i + 1) % verts.length];
      final cross = (p.dx - b.dx) * (a.dy - b.dy) - (a.dx - b.dx) * (p.dy - b.dy);
      if (cross < 0) hasNeg = true;
      if (cross > 0) hasPos = true;
      if (hasNeg && hasPos) return false;
    }
    return true;
  }

  static bool _pointInTriangle(Offset p, Offset a, Offset b, Offset c) {
    double sign(Offset p1, Offset p2, Offset p3) {
      return (p1.dx - p3.dx) * (p2.dy - p3.dy) -
          (p2.dx - p3.dx) * (p1.dy - p3.dy);
    }

    final d1 = sign(p, a, b);
    final d2 = sign(p, b, c);
    final d3 = sign(p, c, a);
    final hasNeg = (d1 < 0) || (d2 < 0) || (d3 < 0);
    final hasPos = (d1 > 0) || (d2 > 0) || (d3 > 0);
    return !(hasNeg && hasPos);
  }

  static bool _angleInSweep(double angle, double start, double sweep) {
    double norm(double a) {
      double res = a % (math.pi * 2);
      if (res < 0) res += math.pi * 2;
      return res;
    }

    final a = norm(angle);
    final s = norm(start);
    final diff = norm(a - s);
    return diff <= sweep + 0.08;
  }
}

/// Mutable runtime screw pinned onto a plate.
class BoardScrew {
  final ScrewSpec spec;
  ScrewState state;
  double blockedShake; // > 0 when user taps a blocked or locked screw
  int iceLayers; // > 0 when encased in frost (Legend mechanic)
  double unlockFlash; // > 0 brief glow when ice cracks or padlock unlocks

  BoardScrew({required this.spec})
      : state = ScrewState.pinned,
        blockedShake = 0.0,
        iceLayers = spec.isFrozen ? 1 : 0,
        unlockFlash = 0.0;

  bool get isOnBoard => state == ScrewState.pinned;
  bool get isFrozen => iceLayers > 0;
}

/// Top toolbox collector slot (holds up to 3 screws of [color]).
class ToolboxSlot {
  final int index;
  bool isLocked;
  ScrewColor? color;
  int filledCount;
  bool isCompleting;
  double completionProgress; // 0..1 animation when full (lid -> 3 stars -> exit)
  bool lidSealed; // true once lid snaps shut (plays seal SFX)
  bool starBurstFired; // true once 3 lid stars lift off toward Star Badge
  double arrivalProgress; // 0..1 smooth left-to-right conveyor slide-in for new box
  bool arrivalAutoPulled; // true once waiting-hole auto-pull ran for this arrived box

  ToolboxSlot({
    required this.index,
    this.isLocked = false,
    this.color,
    this.filledCount = 0,
    this.isCompleting = false,
    this.completionProgress = 0.0,
    this.lidSealed = false,
    this.starBurstFired = false,
    this.arrivalProgress = 1.0,
    this.arrivalAutoPulled = true,
  });

  bool get isArriving => !isLocked && color != null && arrivalProgress < 1.0;

  bool get canAcceptScrew =>
      !isLocked && !isCompleting && color != null && filledCount < 3;
}

/// Animated flying screw moving along an arc from board -> toolbox or waiting hole.
class FlyingScrew {
  final String id;
  final ScrewColor color;
  final Offset startBoardPos; // in board coordinates
  final int? targetToolboxIndex; // non-null if flying to a toolbox
  final int? targetToolboxHole; // 0, 1, 2
  final int? targetWaitingHoleIndex; // non-null if flying to a waiting hole
  double progress; // 0..1

  FlyingScrew({
    required this.id,
    required this.color,
    required this.startBoardPos,
    this.targetToolboxIndex,
    this.targetToolboxHole,
    this.targetWaitingHoleIndex,
    this.progress = 0.0,
  });
}

/// Shattered glass triangle particle for Hammer smash effect.
class GlassShard {
  Offset position;
  Offset velocity;
  double angle;
  double angularVelocity;
  double size;
  Color color;
  double life; // 1 -> 0

  GlassShard({
    required this.position,
    required this.velocity,
    required this.angle,
    required this.angularVelocity,
    required this.size,
    required this.color,
    this.life = 1.0,
  });
}

/// Sparkle burst particle for unscrew / toolbox complete / drill effects.
class SparkleParticle {
  Offset position;
  Offset velocity;
  double size;
  Color color;
  double life; // 1 -> 0

  SparkleParticle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.color,
    this.life = 1.0,
  });
}

/// Shop product catalog item (Bundles & Coin Packs matching reference screenshots).
class ShopProduct {
  final String id;
  final String title;
  final int coins;
  final int drills;
  final int hammers;
  final int brooms;
  final String priceLabel;
  final String? ribbonText;
  final bool isBundle;
  final Color cardTopColor;
  final Color cardBottomColor;

  const ShopProduct({
    required this.id,
    required this.title,
    required this.coins,
    this.drills = 0,
    this.hammers = 0,
    this.brooms = 0,
    required this.priceLabel,
    this.ribbonText,
    this.isBundle = false,
    this.cardTopColor = const Color(0xFF9AC5F8),
    this.cardBottomColor = const Color(0xFF6DA6EB),
  });
}
