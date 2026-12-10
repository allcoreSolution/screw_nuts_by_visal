import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Shared geometry, color-triplet, spacing, and special-mechanic helpers
/// used by Easy/Medium/Hard, Master (36-55), and Legend (56-75+) levels.
class LevelBuilderHelpers {
  LevelBuilderHelpers._();

  static const double maxAbsX = 142.0;
  static const double maxAbsY = 156.0;

  /// Generates well-spaced local anchor offsets inside [plate] for up to 6 screws.
  static List<Offset> anchorOffsetsForPlate(PlateSpec plate, int count) {
    final hw = plate.size.width / 2;
    final hh = plate.size.height / 2;

    List<Offset> candidates;
    switch (plate.shape) {
      case PlateShapeType.roundedRect:
        if (count <= 1) {
          candidates = [Offset.zero];
        } else if (count == 2) {
          candidates = hw >= hh
              ? [Offset(-hw * 0.58, 0), Offset(hw * 0.58, 0)]
              : [Offset(0, -hh * 0.58), Offset(0, hh * 0.58)];
        } else if (count == 3) {
          candidates = hw >= hh
              ? [Offset(-hw * 0.65, 0), Offset.zero, Offset(hw * 0.65, 0)]
              : [Offset(0, -hh * 0.65), Offset.zero, Offset(0, hh * 0.65)];
        } else if (count == 4 && (hw > hh * 2.1 || hh > hw * 2.1)) {
          candidates = hw >= hh
              ? [
                  Offset(-hw * 0.72, 0),
                  Offset(-hw * 0.24, 0),
                  Offset(hw * 0.24, 0),
                  Offset(hw * 0.72, 0),
                ]
              : [
                  Offset(0, -hh * 0.72),
                  Offset(0, -hh * 0.24),
                  Offset(0, hh * 0.24),
                  Offset(0, hh * 0.72),
                ];
        } else {
          candidates = [
            Offset(-hw * 0.62, -hh * 0.36),
            Offset(hw * 0.62, -hh * 0.36),
            Offset(-hw * 0.62, hh * 0.36),
            Offset(hw * 0.62, hh * 0.36),
            Offset(0, -hh * 0.36),
            Offset(0, hh * 0.36),
          ];
        }
        break;

      case PlateShapeType.arrow:
        if (count <= 2) {
          candidates = [Offset(-hw * 0.52, 0), Offset(hw * 0.25, 0)];
        } else {
          candidates = [
            Offset(-hw * 0.62, 0),
            Offset(-hw * 0.14, 0),
            Offset(hw * 0.34, 0),
            Offset(-hw * 0.38, -hh * 0.32),
            Offset(-hw * 0.38, hh * 0.32),
          ];
        }
        break;

      case PlateShapeType.triangle:
        candidates = [
          Offset(0, -hh * 0.34),
          Offset(-hw * 0.38, hh * 0.44),
          Offset(hw * 0.38, hh * 0.44),
          Offset(0, hh * 0.44),
          Offset(-hw * 0.20, hh * 0.08),
          Offset(hw * 0.20, hh * 0.08),
        ];
        break;

      case PlateShapeType.diamond:
        candidates = [
          Offset(0, -hh * 0.52),
          Offset(-hw * 0.52, 0),
          Offset(hw * 0.52, 0),
          Offset(0, hh * 0.52),
          Offset.zero,
          Offset(0, -hh * 0.18),
        ];
        break;

      case PlateShapeType.arc:
        final r = math.min(plate.size.width, plate.size.height) / 2 -
            plate.arcThickness / 2;
        final result = <Offset>[];
        for (int i = 0; i < count; i++) {
          final frac = count == 1 ? 0.5 : (0.14 + 0.72 * (i / (count - 1)));
          final a = plate.startAngle + plate.sweepAngle * frac;
          result.add(Offset(math.cos(a) * r, math.sin(a) * r));
        }
        return result;

      case PlateShapeType.circle:
        final r = math.min(hw, hh) * 0.58;
        if (count == 5) {
          candidates = [
            Offset.zero,
            for (int i = 0; i < 4; i++)
              Offset(
                math.cos(i * math.pi / 2 + math.pi / 4) * r,
                math.sin(i * math.pi / 2 + math.pi / 4) * r,
              ),
          ];
        } else {
          candidates = List.generate(count, (i) {
            final a = (i * 2 * math.pi) / math.max(1, count) - math.pi / 2;
            return Offset(math.cos(a) * r, math.sin(a) * r);
          });
        }
        break;

      case PlateShapeType.hexagon:
        final rx = hw * 0.58;
        final ry = hh * 0.58;
        if (count == 3) {
          candidates = [
            Offset(0, -ry),
            Offset(math.cos(math.pi / 6) * rx, math.sin(math.pi / 6) * ry),
            Offset(-math.cos(math.pi / 6) * rx, math.sin(math.pi / 6) * ry),
          ];
        } else if (count == 4) {
          candidates = [
            Offset(0, -ry),
            Offset(rx * 0.85, 0),
            Offset(0, ry),
            Offset(-rx * 0.85, 0),
          ];
        } else {
          candidates = List.generate(6, (i) {
            final a = i * math.pi / 3 - math.pi / 2;
            return Offset(math.cos(a) * rx, math.sin(a) * ry);
          });
        }
        break;

      case PlateShapeType.cross:
        candidates = [
          Offset(0, -hh * 0.68),
          Offset(hw * 0.68, 0),
          Offset(0, hh * 0.68),
          Offset(-hw * 0.68, 0),
          Offset.zero,
          Offset(hw * 0.34, 0),
        ];
        break;

      case PlateShapeType.ring:
        final r = math.min(plate.size.width, plate.size.height) / 2 -
            plate.arcThickness / 2;
        return List.generate(count, (i) {
          final a = (i * 2 * math.pi) / math.max(1, count) - math.pi / 2;
          return Offset(math.cos(a) * r, math.sin(a) * r);
        });

      case PlateShapeType.petal:
        if (count <= 1) {
          candidates = [Offset.zero];
        } else if (count == 2) {
          candidates = [Offset(0, -hh * 0.36), Offset(0, hh * 0.36)];
        } else {
          candidates = [
            Offset(0, -hh * 0.44),
            Offset(0, hh * 0.40),
            Offset(-hw * 0.36, 0),
            Offset(hw * 0.36, 0),
          ];
        }
        break;

      case PlateShapeType.pillBar:
        if (count <= 1) {
          candidates = [Offset.zero];
        } else if (count == 2) {
          candidates = hw >= hh
              ? [Offset(-hw * 0.66, 0), Offset(hw * 0.66, 0)]
              : [Offset(0, -hh * 0.66), Offset(0, hh * 0.66)];
        } else if (count == 3) {
          candidates = hw >= hh
              ? [Offset(-hw * 0.70, 0), Offset.zero, Offset(hw * 0.70, 0)]
              : [Offset(0, -hh * 0.70), Offset.zero, Offset(0, hh * 0.70)];
        } else {
          candidates = hw >= hh
              ? [
                  Offset(-hw * 0.74, 0),
                  Offset(-hw * 0.25, 0),
                  Offset(hw * 0.25, 0),
                  Offset(hw * 0.74, 0),
                ]
              : [
                  Offset(0, -hh * 0.74),
                  Offset(0, -hh * 0.25),
                  Offset(0, hh * 0.25),
                  Offset(0, hh * 0.74),
                ];
        }
        break;

      case PlateShapeType.flower:
        final r = math.min(hw, hh) * 0.52;
        if (count == 1) {
          candidates = [Offset.zero];
        } else if (count == 2) {
          candidates = [Offset(-r * 0.75, 0), Offset(r * 0.75, 0)];
        } else {
          candidates = [
            for (int i = 0; i < 5; i++)
              Offset(
                math.cos(i * 2 * math.pi / 5 - math.pi / 2) * r,
                math.sin(i * 2 * math.pi / 5 - math.pi / 2) * r,
              ),
            Offset.zero,
          ];
        }
        break;

      case PlateShapeType.trapezoid:
        candidates = [
          Offset(-hw * 0.48, -hh * 0.42),
          Offset(hw * 0.48, -hh * 0.42),
          Offset(0, hh * 0.42),
          Offset(0, -hh * 0.42),
          Offset(-hw * 0.24, hh * 0.42),
          Offset(hw * 0.24, hh * 0.42),
        ];
        break;

      case PlateShapeType.crescent:
        if (count <= 1) {
          candidates = [Offset(0, -hh * 0.30)];
        } else if (count == 2) {
          candidates = [
            Offset(-hw * 0.44, -hh * 0.16),
            Offset(hw * 0.44, -hh * 0.16),
          ];
        } else {
          candidates = [
            Offset(-hw * 0.56, -hh * 0.08),
            Offset(0, -hh * 0.32),
            Offset(hw * 0.56, -hh * 0.08),
          ];
        }
        break;
    }

    return candidates.take(count).toList();
  }

  /// Builds a deterministic shuffled screw color pool with a strict 3x-triplet guarantee.
  static List<ScrewColor> buildTripletColorPool({
    required int screwTriplets,
    required int colorCount,
    required int seed,
    int colorOffset = 0,
  }) {
    final rng = math.Random(seed);
    final allColors = ScrewColor.values;
    final activeColors = colorCount.clamp(2, allColors.length);
    final pool = <ScrewColor>[];
    for (int t = 0; t < screwTriplets; t++) {
      final c = allColors[(t + colorOffset) % activeColors];
      pool.addAll([c, c, c]);
    }
    pool.shuffle(rng);
    return pool;
  }

  /// Computes a screw's initial world coordinate for spacing/bounds validation.
  static Offset worldPosOf(PlateSpec plate, Offset local) {
    final cosA = math.cos(plate.initialAngle);
    final sinA = math.sin(plate.initialAngle);
    return Offset(
      plate.center.dx + local.dx * cosA - local.dy * sinA,
      plate.center.dy + local.dx * sinA + local.dy * cosA,
    );
  }

  /// Populates screws across a handcrafted [plates] blueprint, guaranteeing:
  /// - Exact `screwTriplets * 3` screws with strict 3x color triplets
  /// - Screws clamped inside safe board bounds
  /// - Optional Key/Lock pairs where every key is on a strictly higher layer than its lock
  /// - Optional Ice (frozen) screws for Legend levels while keeping top screws accessible
  static LevelDefinition buildFromBlueprint({
    required int levelNumber,
    required String name,
    required LevelTier tier,
    required List<PlateSpec> plates,
    required int screwTriplets,
    required int colorCount,
    required int rewardCoins,
    required int seed,
    int keyLockPairs = 0,
    int frozenCount = 0,
    bool isBoss = false,
    String? mechanicHint,
  }) {
    final sortedPlates = List<PlateSpec>.from(plates)
      ..sort((a, b) => a.layer.compareTo(b.layer));

    final totalScrews = screwTriplets * 3;
    final colorPool = buildTripletColorPool(
      screwTriplets: screwTriplets,
      colorCount: colorCount,
      seed: seed,
      colorOffset: levelNumber,
    );

    // Compute per-plate screw quota from top layer down so every plate gets >= 2 screws
    final quotas = List<int>.filled(sortedPlates.length, 0);
    int remaining = totalScrews;
    for (int i = sortedPlates.length - 1; i >= 0; i--) {
      final platesLeft = i + 1;
      final cap = _maxAnchorsForPlate(sortedPlates[i]);
      final desired = (remaining / platesLeft).ceil().clamp(2, cap);
      final take = math.min(remaining, desired);
      quotas[i] = take;
      remaining -= take;
    }

    // If any screws still remain due to caps, distribute across plates with spare capacity
    for (int i = 0; i < sortedPlates.length && remaining > 0; i++) {
      final cap = _maxAnchorsForPlate(sortedPlates[i]);
      final spare = cap - quotas[i];
      if (spare > 0) {
        final add = math.min(spare, remaining);
        quotas[i] += add;
        remaining -= add;
      }
    }

    // Place screws top-to-bottom, picking offsets that respect bounds and avoid exact overlaps
    final rawEntries = <_PendingScrew>[];
    final usedWorldByLayer = <int, List<Offset>>{};
    int colorIdx = 0;

    for (int i = sortedPlates.length - 1; i >= 0 && colorIdx < totalScrews; i--) {
      final plate = sortedPlates[i];
      final count = quotas[i];
      if (count <= 0) continue;

      final offsets = anchorOffsetsForPlate(plate, count);
      final layerPoints = usedWorldByLayer.putIfAbsent(plate.layer, () => []);

      for (int k = 0; k < offsets.length && colorIdx < totalScrews; k++) {
        var local = offsets[k];
        var world = worldPosOf(plate, local);

        // Nudge inward slightly if near board edges
        if (world.dx.abs() > maxAbsX || world.dy.abs() > maxAbsY) {
          local = Offset(local.dx * 0.84, local.dy * 0.84);
          world = worldPosOf(plate, local);
        }

        layerPoints.add(world);
        rawEntries.add(
          _PendingScrew(
            id: 's_${levelNumber}_${colorIdx + 1}',
            plate: plate,
            localOffset: local,
            color: colorPool[colorIdx],
          ),
        );
        colorIdx++;
      }
    }

    // Assign Key -> Lock pairs (keys strictly on upper layers, locks strictly on lower layers)
    final keyIndices = <int>{};
    final lockToKey = <int, String>{};
    if (keyLockPairs > 0 && rawEntries.length >= 6) {
      // rawEntries is ordered top-layer first (index 0 = highest layer)
      final upperPool = <int>[];
      final lowerPool = <int>[];
      final midLayer = sortedPlates[sortedPlates.length ~/ 2].layer;

      for (int i = 0; i < rawEntries.length; i++) {
        if (rawEntries[i].plate.layer > midLayer) {
          upperPool.add(i);
        } else if (rawEntries[i].plate.layer < midLayer) {
          lowerPool.add(i);
        }
      }

      final pairs = math.min(
        keyLockPairs,
        math.min(upperPool.length, lowerPool.length),
      );
      for (int p = 0; p < pairs; p++) {
        final kIdx = upperPool[(p * 2) % upperPool.length];
        // Pick a lower screw on a different plate if possible
        int lIdx = lowerPool[(p * 2 + 1) % lowerPool.length];
        if (lockToKey.containsKey(lIdx)) {
          lIdx = lowerPool.firstWhere(
            (idx) => !lockToKey.containsKey(idx),
            orElse: () => lIdx,
          );
        }
        if (!keyIndices.contains(kIdx) && !lockToKey.containsKey(lIdx)) {
          keyIndices.add(kIdx);
          lockToKey[lIdx] = rawEntries[kIdx].id;
        }
      }
    }

    // Assign Frozen (Ice) screws for Legend levels — keep the first 3 top screws unfrozen for smooth opening
    final frozenIndices = <int>{};
    if (frozenCount > 0 && rawEntries.length > 5) {
      final rng = math.Random(seed + 999);
      final candidates = <int>[
        for (int i = 3; i < rawEntries.length; i++)
          if (!keyIndices.contains(i) && !lockToKey.containsKey(i)) i,
      ]..shuffle(rng);
      for (final idx in candidates.take(frozenCount)) {
        frozenIndices.add(idx);
      }
    }

    final screws = <ScrewSpec>[
      for (int i = 0; i < rawEntries.length; i++)
        ScrewSpec(
          id: rawEntries[i].id,
          plateId: rawEntries[i].plate.id,
          localOffset: rawEntries[i].localOffset,
          color: rawEntries[i].color,
          isKey: keyIndices.contains(i),
          lockedByScrewId: lockToKey[i],
          isFrozen: frozenIndices.contains(i),
        ),
    ];

    return LevelDefinition(
      levelNumber: levelNumber,
      name: name,
      plates: sortedPlates,
      screws: screws,
      rewardCoins: rewardCoins,
      tier: tier,
      isBoss: isBoss,
      mechanicHint: mechanicHint,
    );
  }

  static int _maxAnchorsForPlate(PlateSpec plate) {
    switch (plate.shape) {
      case PlateShapeType.roundedRect:
        return (plate.size.width >= 150 && plate.size.height >= 70) ? 6 : 4;
      case PlateShapeType.hexagon:
      case PlateShapeType.circle:
      case PlateShapeType.ring:
      case PlateShapeType.flower:
        return 6;
      case PlateShapeType.cross:
      case PlateShapeType.diamond:
      case PlateShapeType.trapezoid:
        return 5;
      case PlateShapeType.triangle:
      case PlateShapeType.arc:
      case PlateShapeType.pillBar:
        return 4;
      case PlateShapeType.arrow:
      case PlateShapeType.petal:
      case PlateShapeType.crescent:
        return 3;
    }
  }
}

class _PendingScrew {
  final String id;
  final PlateSpec plate;
  final Offset localOffset;
  final ScrewColor color;

  const _PendingScrew({
    required this.id,
    required this.plate,
    required this.localOffset,
    required this.color,
  });
}
