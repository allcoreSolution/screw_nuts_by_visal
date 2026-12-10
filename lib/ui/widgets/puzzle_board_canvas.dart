import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../state/game_store.dart';
import 'cartoon_icons.dart';

/// Interactive 2D Glass-Plate Physics & Screw Puzzle Canvas.
/// Converts screen taps cleanly into logical board coordinates [-160..160, -180..180].
class PuzzleBoardCanvas extends StatelessWidget {
  final GameStore store;

  const PuzzleBoardCanvas({super.key, required this.store});

  static const double logicalWidth = 320.0;
  static const double logicalHeight = 350.0;

  /// Converts a logical board point into local canvas pixel coordinates.
  static Offset boardToCanvasLocal(Offset boardPt, Size canvasSize) {
    final scale = math.min(
      canvasSize.width / logicalWidth,
      canvasSize.height / logicalHeight,
    ).clamp(0.65, 1.45);
    final center = Offset(canvasSize.width / 2, canvasSize.height / 2);
    return Offset(
      center.dx + boardPt.dx * scale,
      center.dy + boardPt.dy * scale,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / logicalWidth,
          constraints.maxHeight / logicalHeight,
        ).clamp(0.65, 1.45);
        final center = Offset(constraints.maxWidth / 2, constraints.maxHeight / 2);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final local = details.localPosition;
            final boardPt = Offset(
              (local.dx - center.dx) / scale,
              (local.dy - center.dy) / scale,
            );
            store.handleBoardTap(boardPt);
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _PuzzleBoardPainter(
              store: store,
              scale: scale,
              center: center,
            ),
          ),
        );
      },
    );
  }
}

class _PuzzleBoardPainter extends CustomPainter {
  final GameStore store;
  final double scale;
  final Offset center;

  _PuzzleBoardPainter({
    required this.store,
    required this.scale,
    required this.center,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Subtle hammer screen shake
    final shakeAmp = store.screenShake * 6.0;
    final shakeX = shakeAmp > 0 ? math.sin(store.screenShake * 45) * shakeAmp : 0.0;
    final shakeY = shakeAmp > 0 ? math.cos(store.screenShake * 38) * shakeAmp : 0.0;

    canvas.translate(center.dx + shakeX, center.dy + shakeY);
    canvas.scale(scale);

    // 1. Draw subtle background screw mounting holes on board for pins already unscrewed
    for (final s in store.screws) {
      if (!s.isOnBoard) {
        final plate = store.plates.where((p) => p.spec.id == s.spec.plateId).firstOrNull;
        if (plate != null && plate.state == PlatePhysicsState.fixed) {
          final holePos = plate.localToWorld(s.spec.localOffset);
          canvas.drawCircle(
            holePos,
            7.5,
            Paint()..color = const Color(0xFF9EA3AC).withValues(alpha: 0.45),
          );
        }
      }
    }

    final isHammerMode = store.activeBoosterMode == BoosterType.hammer;

    // 2. Render plates strictly layer-by-layer (bottom -> top) with their pinned screws!
    for (final plate in store.plates) {
      if (plate.state == PlatePhysicsState.removed ||
          plate.state == PlatePhysicsState.smashed) {
        continue;
      }

      final isPendingSmash = plate.spec.id == store.pendingSmashPlateId;
      _drawGlassPlate(
        canvas,
        plate,
        highlightForHammer: (isHammerMode && plate.isActive) || isPendingSmash,
        showCrackLines: isPendingSmash,
      );

      // Draw empty pin holes on the plate (where screws were removed while plate still exists)
      final plateScrews =
          store.screws.where((s) => s.spec.plateId == plate.spec.id).toList();
      for (final screw in plateScrews) {
        final pos = plate.localToWorld(screw.spec.localOffset);
        if (!screw.isOnBoard) {
          canvas.drawCircle(
            pos,
            7.0,
            Paint()..color = Colors.white.withValues(alpha: 0.72),
          );
          canvas.drawCircle(
            pos,
            5.2,
            Paint()..color = const Color(0xFF7D838E).withValues(alpha: 0.55),
          );
        }
      }

      // Draw active pinned screws on this plate
      for (final screw in plateScrews) {
        if (!screw.isOnBoard) continue;
        var pos = plate.localToWorld(screw.spec.localOffset);
        if (screw.blockedShake > 0) {
          pos += Offset(math.sin(screw.blockedShake * 34) * 4.5, 0);
        }
        final blocked = store.isScrewBlocked(screw);
        final locked = store.isScrewLocked(screw);
        drawCartoonScrew(
          canvas,
          pos,
          14.5,
          screw.spec.color,
          opacity: (blocked || locked) ? 0.65 : 1.0,
        );

        // Ice / Frost overlay (Legend mechanic)
        if (screw.isFrozen) {
          _drawIceOverlay(canvas, pos, 16.5, opacity: blocked ? 0.72 : 1.0);
        }

        // Golden Key emblem (Master & Legend mechanic)
        if (screw.spec.isKey) {
          _drawKeyOverlay(canvas, pos, 14.5, opacity: blocked ? 0.7 : 1.0);
        }

        // Golden Padlock overlay when waiting for its paired key
        if (locked) {
          _drawLockOverlay(canvas, pos, 14.5, opacity: blocked ? 0.72 : 1.0);
        }

        // Unlock / Ice-Crack Flash Ring
        if (screw.unlockFlash > 0) {
          final f = screw.unlockFlash.clamp(0.0, 1.0);
          final flashR = 14.5 + (1.0 - f) * 16.0;
          canvas.drawCircle(
            pos,
            flashR,
            Paint()
              ..color = (screw.spec.lockedByScrewId != null
                      ? const Color(0xFFFFD53D)
                      : const Color(0xFF7DD3FC))
                  .withValues(alpha: f * 0.9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2 * f,
          );
        }
      }
    }

    // 3. Draw Flying Screws soaring smoothly up toward toolboxes / waiting holes
    for (final fly in store.flyingScrews) {
      final t = Curves.easeInOutCubic.transform(fly.progress.clamp(0.0, 1.0));
      // Target point near top of board above the respective column
      double targetX = 0;
      double targetY = -195;
      if (fly.targetToolboxIndex != null) {
        targetX = -112.0 + fly.targetToolboxIndex! * 74.0;
        targetY = -210.0;
      } else if (fly.targetWaitingHoleIndex != null) {
        final count = store.waitingHoles.length;
        final span = (count - 1) * 28.0;
        targetX = -span / 2 + fly.targetWaitingHoleIndex! * 28.0;
        targetY = -170.0;
      }
      final arcLift = math.sin(t * math.pi) * 34.0;
      final cur = Offset(
        fly.startBoardPos.dx + (targetX - fly.startBoardPos.dx) * t,
        fly.startBoardPos.dy + (targetY - fly.startBoardPos.dy) * t - arcLift,
      );
      final screwScale = 1.0 + math.sin(t * math.pi) * 0.25;
      drawCartoonScrew(
        canvas,
        cur,
        14.5 * screwScale,
        fly.color,
        rotation: t * math.pi * 4,
      );
    }

    // 4. Draw Shattered Glass Shards (Hammer VFX)
    for (final shard in store.glassShards) {
      canvas.save();
      canvas.translate(shard.position.dx, shard.position.dy);
      canvas.rotate(shard.angle);
      final p = Path()
        ..moveTo(0, -shard.size)
        ..lineTo(shard.size * 0.85, shard.size * 0.7)
        ..lineTo(-shard.size * 0.75, shard.size * 0.5)
        ..close();
      final alpha = shard.life.clamp(0.0, 1.0);
      canvas.drawPath(p, Paint()..color = shard.color.withValues(alpha: alpha * 0.85));
      canvas.drawPath(
        p,
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.restore();
    }

    // 5. Draw Sparkle Burst Particles
    for (final sp in store.sparkles) {
      final alpha = sp.life.clamp(0.0, 1.0);
      final r = sp.size * alpha;
      canvas.drawCircle(
        sp.position,
        r,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
      canvas.drawCircle(
        sp.position,
        r * 0.65,
        Paint()..color = sp.color.withValues(alpha: alpha),
      );
    }

    canvas.restore();
  }

  void _drawGlassPlate(
    Canvas canvas,
    GlassPlate plate, {
    bool highlightForHammer = false,
    bool showCrackLines = false,
  }) {
    canvas.save();
    canvas.translate(plate.position.dx, plate.position.dy);
    canvas.rotate(plate.angle);

    final path = _buildPlatePath(plate.spec);

    // 1. Soft drop shadow beneath the acrylic plate
    canvas.save();
    canvas.translate(2.5, 4.5);
    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: 0.14 * plate.opacity),
    );
    canvas.restore();

    // 2. Material fill (Translucent Acrylic Glass, Warm Wood Plank, or Royal Gold)
    final material = plate.spec.material;
    if (material == PlateMaterial.woodPlank) {
      final w = plate.spec.size.width;
      final h = plate.spec.size.height;
      final base = plate.spec.color;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.lerp(base, const Color(0xFFFFE4B5), 0.22)!
                  .withValues(alpha: plate.opacity),
              base.withValues(alpha: plate.opacity),
              Color.lerp(base, const Color(0xFF6B3A14), 0.25)!
                  .withValues(alpha: plate.opacity),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
      );
      // Subtle wood-grain texture lines clipped inside plank
      canvas.save();
      canvas.clipPath(path);
      final grainPaint = Paint()
        ..color = const Color(0xFF5C3110).withValues(alpha: 0.16 * plate.opacity)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      final horizontal = w >= h;
      if (horizontal) {
        for (double gy = -h * 0.35; gy <= h * 0.35; gy += 7.5) {
          canvas.drawLine(Offset(-w * 0.55, gy), Offset(w * 0.55, gy + 1.5), grainPaint);
        }
      } else {
        for (double gx = -w * 0.35; gx <= w * 0.35; gx += 7.5) {
          canvas.drawLine(Offset(gx, -h * 0.55), Offset(gx + 1.5, h * 0.55), grainPaint);
        }
      }
      canvas.restore();
    } else if (material == PlateMaterial.brushedSteel) {
      final w = plate.spec.size.width;
      final h = plate.spec.size.height;
      final base = plate.spec.color;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.lerp(base, Colors.white, 0.42)!.withValues(alpha: 0.96 * plate.opacity),
              base.withValues(alpha: 0.96 * plate.opacity),
              Color.lerp(base, const Color(0xFF475569), 0.30)!
                  .withValues(alpha: 0.96 * plate.opacity),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
      );
      // Subtle brushed-steel metallic horizontal grain clipped inside plate
      canvas.save();
      canvas.clipPath(path);
      final brushPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.22 * plate.opacity)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      for (double gy = -h * 0.48; gy <= h * 0.48; gy += 4.5) {
        canvas.drawLine(Offset(-w * 0.55, gy), Offset(w * 0.55, gy), brushPaint);
      }
      canvas.restore();
    } else if (material == PlateMaterial.royalGold) {
      final w = plate.spec.size.width;
      final h = plate.spec.size.height;
      final base = plate.spec.color;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.lerp(base, const Color(0xFFFFF4B8), 0.35)!
                  .withValues(alpha: 0.94 * plate.opacity),
              base.withValues(alpha: 0.94 * plate.opacity),
              Color.lerp(base, const Color(0xFFB56E0A), 0.32)!
                  .withValues(alpha: 0.94 * plate.opacity),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = plate.spec.color.withValues(alpha: 0.82 * plate.opacity)
          ..style = PaintingStyle.fill,
      );
    }

    // 3. Subtle glossy top reflection highlight (for acrylic glass & royal gold)
    if (material != PlateMaterial.woodPlank && material != PlateMaterial.brushedSteel) {
      canvas.save();
      canvas.clipPath(path);
      final w = plate.spec.size.width;
      final h = plate.spec.size.height;
      final glossPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.36 * plate.opacity),
            Colors.white.withValues(alpha: 0.0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h));
      canvas.drawRect(
        Rect.fromCenter(center: Offset(0, -h * 0.18), width: w * 1.2, height: h * 0.55),
        glossPaint,
      );
      canvas.restore();
    }

    // 4. Crisp white glass edge outline (exact look from screenshots!)
    final isGreyBase = plate.spec.layer == 0;
    if (showCrackLines) {
      // Spider-web fracture crack lines right before shattering
      canvas.save();
      canvas.clipPath(path);
      final hitLocal = store.hammerTargetBoardPos != null
          ? plate.worldToLocal(store.hammerTargetBoardPos!)
          : Offset.zero;
      final crackDark = Paint()
        ..color = const Color(0xFF4B5563).withValues(alpha: 0.78)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final crackLight = Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      const crackAngles = [-2.55, -1.75, -0.82, 0.25, 1.25, 2.25];
      for (int i = 0; i < crackAngles.length; i++) {
        final a = crackAngles[i];
        final mid = Offset(
          hitLocal.dx + math.cos(a) * 26,
          hitLocal.dy + math.sin(a) * 26,
        );
        final end = Offset(
          hitLocal.dx + math.cos(a + (i.isEven ? 0.18 : -0.18)) * 78,
          hitLocal.dy + math.sin(a + (i.isEven ? 0.18 : -0.18)) * 78,
        );
        final cp = Path()
          ..moveTo(hitLocal.dx, hitLocal.dy)
          ..lineTo(mid.dx, mid.dy)
          ..lineTo(end.dx, end.dy);
        canvas.drawPath(cp, crackDark);
        canvas.drawPath(cp.shift(const Offset(1.0, 1.0)), crackLight);
      }
      canvas.restore();
    }

    final Color rimColor;
    final double rimWidth;
    if (highlightForHammer) {
      rimColor = const Color(0xFFFFEB3B);
      rimWidth = 4.2;
    } else if (material == PlateMaterial.woodPlank) {
      rimColor = const Color(0xFF7C2D12).withValues(alpha: 0.95 * plate.opacity);
      rimWidth = 3.0;
    } else if (material == PlateMaterial.brushedSteel) {
      rimColor = const Color(0xFF5B6B7C).withValues(alpha: 0.95 * plate.opacity);
      rimWidth = 2.5;
    } else if (material == PlateMaterial.royalGold) {
      rimColor = const Color(0xFFFFF3B0).withValues(alpha: 0.96 * plate.opacity);
      rimWidth = 3.0;
    } else if (isGreyBase) {
      rimColor = const Color(0xFF7B8086).withValues(alpha: 0.85);
      rimWidth = 2.8;
    } else {
      rimColor = Colors.white.withValues(alpha: 0.96 * plate.opacity);
      rimWidth = 3.4;
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();
  }

  Path _buildPlatePath(PlateSpec spec) {
    final hw = spec.size.width / 2;
    final hh = spec.size.height / 2;

    switch (spec.shape) {
      case PlateShapeType.roundedRect:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: spec.size.width,
                height: spec.size.height,
              ),
              const Radius.circular(12),
            ),
          );

      case PlateShapeType.circle:
        return Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: spec.size.width,
              height: spec.size.height,
            ),
          );

      case PlateShapeType.diamond:
        return Path()
          ..moveTo(0, -hh)
          ..lineTo(hw, 0)
          ..lineTo(0, hh)
          ..lineTo(-hw, 0)
          ..close();

      case PlateShapeType.triangle:
        // Softly rounded cartoon triangle
        final p1 = Offset(0, -hh);
        final p2 = Offset(hw, hh);
        final p3 = Offset(-hw, hh);
        return _roundedPolygonPath([p1, p2, p3], 10);

      case PlateShapeType.arrow:
        // Pointed pencil / bar shape matching screenshot's pink bar
        final pts = [
          Offset(-hw, -hh),
          Offset(hw * 0.42, -hh),
          Offset(hw, 0),
          Offset(hw * 0.42, hh),
          Offset(-hw, hh),
        ];
        return _roundedPolygonPath(pts, 7);

      case PlateShapeType.arc:
        final outerR = math.min(spec.size.width, spec.size.height) / 2;
        final innerR = math.max(8.0, outerR - spec.arcThickness);
        final outerRect = Rect.fromCircle(center: Offset.zero, radius: outerR);
        final innerRect = Rect.fromCircle(center: Offset.zero, radius: innerR);
        final endAngle = spec.startAngle + spec.sweepAngle;

        final path = Path()
          ..arcTo(outerRect, spec.startAngle, spec.sweepAngle, true)
          ..lineTo(math.cos(endAngle) * innerR, math.sin(endAngle) * innerR)
          ..arcTo(innerRect, endAngle, -spec.sweepAngle, false)
          ..close();
        return path;

      case PlateShapeType.hexagon:
        final pts = List<Offset>.generate(6, (i) {
          final a = i * math.pi / 3 - math.pi / 2;
          return Offset(math.cos(a) * hw, math.sin(a) * hh);
        });
        return _roundedPolygonPath(pts, 9);

      case PlateShapeType.cross:
        final armW = spec.size.width * 0.21;
        final armH = spec.size.height * 0.21;
        final pts = [
          Offset(-armW, -hh),
          Offset(armW, -hh),
          Offset(armW, -armH),
          Offset(hw, -armH),
          Offset(hw, armH),
          Offset(armW, armH),
          Offset(armW, hh),
          Offset(-armW, hh),
          Offset(-armW, armH),
          Offset(-hw, armH),
          Offset(-hw, -armH),
          Offset(-armW, -armH),
        ];
        return _roundedPolygonPath(pts, 6);

      case PlateShapeType.ring:
        final outerR = math.min(spec.size.width, spec.size.height) / 2;
        final innerR = math.max(8.0, outerR - spec.arcThickness);
        return Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: outerR))
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: innerR));

      case PlateShapeType.petal:
        // Graceful lotus/teardrop petal with pointed tip at top and rounded base
        return Path()
          ..moveTo(0, -hh)
          ..cubicTo(hw * 0.95, -hh * 0.45, hw * 1.05, hh * 0.45, 0, hh)
          ..cubicTo(-hw * 1.05, hh * 0.45, -hw * 0.95, -hh * 0.45, 0, -hh)
          ..close();

      case PlateShapeType.pillBar:
        final radius = math.min(hw, hh);
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: spec.size.width,
                height: spec.size.height,
              ),
              Radius.circular(radius),
            ),
          );

      case PlateShapeType.flower:
        // Crisp 5-petal scalloped blossom path
        final baseR = math.min(spec.size.width, spec.size.height) / 2;
        final path = Path();
        const lobes = 5;
        const step = (math.pi * 2) / lobes;
        for (int i = 0; i < lobes; i++) {
          final aStart = i * step - math.pi / 2 - step * 0.5;
          final aMid = i * step - math.pi / 2;
          final aEnd = aStart + step;
          final innerR = baseR * 0.50;
          final outerR = baseR * 1.02;
          final pStart = Offset(math.cos(aStart) * innerR, math.sin(aStart) * innerR);
          final pEnd = Offset(math.cos(aEnd) * innerR, math.sin(aEnd) * innerR);
          final c1 = Offset(
            math.cos(aMid - step * 0.34) * outerR,
            math.sin(aMid - step * 0.34) * outerR,
          );
          final c2 = Offset(
            math.cos(aMid + step * 0.34) * outerR,
            math.sin(aMid + step * 0.34) * outerR,
          );
          if (i == 0) path.moveTo(pStart.dx, pStart.dy);
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, pEnd.dx, pEnd.dy);
        }
        path.close();
        return path;

      case PlateShapeType.trapezoid:
        final topHalf = hw;
        final botHalf = hw * 0.42;
        return _roundedPolygonPath([
          Offset(-topHalf, -hh),
          Offset(topHalf, -hh),
          Offset(botHalf, hh),
          Offset(-botHalf, hh),
        ], 10);

      case PlateShapeType.crescent:
        // Sweeping curved palm frond / warrior plume / curved steel blade
        return Path()
          ..moveTo(-hw, hh * 0.16)
          ..quadraticBezierTo(0, -hh * 1.05, hw, hh * 0.16)
          ..quadraticBezierTo(0, -hh * 0.12, -hw, hh * 0.16)
          ..close();
    }
  }

  void _drawIceOverlay(Canvas canvas, Offset center, double r, {double opacity = 1.0}) {
    final pts = List<Offset>.generate(6, (i) {
      final a = i * math.pi / 3 + math.pi / 6;
      return Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r);
    });
    final icePath = _roundedPolygonPath(pts, 3.5);
    canvas.drawPath(
      icePath,
      Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.52 * opacity),
    );
    canvas.drawPath(
      icePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.92 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Crisp frost facet sheen
    canvas.drawLine(
      Offset(center.dx - r * 0.45, center.dy - r * 0.35),
      Offset(center.dx + r * 0.20, center.dy - r * 0.62),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9 * opacity)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawKeyOverlay(Canvas canvas, Offset center, double r, {double opacity = 1.0}) {
    // Golden halo ring around key screw
    canvas.drawCircle(
      center,
      r + 2.5,
      Paint()
        ..color = const Color(0xFFFFD53D).withValues(alpha: 0.95 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    // Small golden key badge on top-right edge
    final badge = Offset(center.dx + r * 0.62, center.dy - r * 0.62);
    canvas.drawCircle(
      badge,
      7.2,
      Paint()..color = const Color(0xFF78350F).withValues(alpha: opacity),
    );
    canvas.drawCircle(
      badge,
      5.8,
      Paint()..color = const Color(0xFFFFD53D).withValues(alpha: opacity),
    );
    // Key bow + shaft
    final kp = Paint()
      ..color = const Color(0xFF5A2B00).withValues(alpha: opacity)
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(badge.dx - 1.6, badge.dy), 2.1, kp);
    canvas.drawLine(Offset(badge.dx + 0.5, badge.dy), Offset(badge.dx + 3.6, badge.dy), kp);
    canvas.drawLine(Offset(badge.dx + 2.6, badge.dy), Offset(badge.dx + 2.6, badge.dy + 1.8), kp);
  }

  void _drawLockOverlay(Canvas canvas, Offset center, double r, {double opacity = 1.0}) {
    // Dark gold lock ring
    canvas.drawCircle(
      center,
      r + 1.8,
      Paint()
        ..color = const Color(0xFF92400E).withValues(alpha: 0.9 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Padlock shackle
    canvas.drawArc(
      Rect.fromCenter(center: Offset(center.dx, center.dy - 3.5), width: 9.0, height: 9.5),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFE066).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    // Padlock body
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(center.dx, center.dy + 2.5), width: 13.0, height: 10.0),
      const Radius.circular(2.6),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFF59E0B).withValues(alpha: opacity));
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF451A03).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Keyhole dot
    canvas.drawCircle(
      Offset(center.dx, center.dy + 2.4),
      1.6,
      Paint()..color = const Color(0xFF451A03).withValues(alpha: opacity),
    );
  }

  Path _roundedPolygonPath(List<Offset> pts, double cornerRadius) {
    final path = Path();
    final n = pts.length;
    for (int i = 0; i < n; i++) {
      final prev = pts[(i - 1 + n) % n];
      final curr = pts[i];
      final next = pts[(i + 1) % n];

      final v1 = prev - curr;
      final v2 = next - curr;
      final r = math.min(cornerRadius, math.min(v1.distance, v2.distance) * 0.35);
      final start = curr + (v1 / v1.distance) * r;
      final end = curr + (v2 / v2.distance) * r;

      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _PuzzleBoardPainter oldDelegate) => true;
}
