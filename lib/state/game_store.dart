import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../levels/level_generator.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_pack.dart';

/// Event emitted when a 3-screw toolbox lid seals shut and launches 3 stars.
class BoxCompleteEvent {
  final int sequence;
  final int slotIndex;
  final ScrewColor color;
  final int targetPercent;

  const BoxCompleteEvent({
    required this.sequence,
    required this.slotIndex,
    required this.color,
    required this.targetPercent,
  });
}

/// Central game state, 2D physics simulation, booster engine, and persistence store.
class GameStore extends ChangeNotifier {
  static const String _kLevel = 'osn_level';
  static const String _kHighestLevel = 'osn_highest_level';
  static const String _kCoins = 'osn_coins';
  static const String _kDrills = 'osn_drills';
  static const String _kHammers = 'osn_hammers';
  static const String _kBrooms = 'osn_brooms';
  static const String _kSound = 'osn_sound';
  static const String _kHaptics = 'osn_haptics';
  static const String _kTheme = 'osn_theme';
  static const String _kThemesUnlocked = 'osn_themes_unlocked';
  static const String _kStars = 'osn_stars';
  static const String _kStreak = 'osn_daily_streak';
  static const String _kLastDaily = 'osn_daily_last';
  static const String _kLevelsWon = 'osn_levels_won';
  static const String _kUnlockedLevels = 'osn_unlocked_levels';
  static const String _kUnlockedTiers = 'osn_unlocked_tiers';

  /// Daily reward coins for day 1..7 (day 7 also grants a free Hammer).
  static const List<int> dailyRewards = [50, 75, 100, 150, 200, 300, 500];

  // Persistent Player Progress & Inventory (matches reference screenshots!)
  int currentLevel = 1;
  int highestLevel = 1;
  int coins = 200;
  int drillCount = 0;
  int hammerCount = 1;
  int broomCount = 1;
  bool soundEnabled = true;
  bool hapticsEnabled = true;

  // Themes, stars, non-linear unlocks, daily reward & stats
  String selectedThemeId = 'classic';
  final Set<String> unlockedThemeIds = {'classic', 'night'};
  final Set<int> unlockedLevels = {};
  final Set<String> unlockedTierIds = {};
  final Map<int, int> levelStars = {};
  int dailyStreak = 0;
  String lastDailyClaimKey = '';
  int levelsWon = 0;
  int lastStars = 0;
  int lastTierBonus = 0;
  bool lastLevelClearedTier = false;
  int _peakWaitingUsed = 0;
  bool _boosterUsedThisLevel = false;

  /// Bumped whenever saved progress changes (coins, level, theme, settings...).
  /// Menu screens listen to this instead of the 60 FPS game ticker.
  final ValueNotifier<int> meta = ValueNotifier<int>(0);

  // Active Level State
  late LevelDefinition levelDef;
  List<GlassPlate> plates = [];
  List<BoardScrew> screws = [];
  List<ToolboxSlot> toolboxes = [];
  List<ScrewColor?> waitingHoles = []; // default 5, up to 7 via Drill
  final List<ScrewColor> _toolboxQueue = [];
  final Map<ScrewColor, int> _preClearedPerColor = {};

  // Animations & VFX
  final List<FlyingScrew> flyingScrews = [];
  final List<GlassShard> glassShards = [];
  final List<SparkleParticle> sparkles = [];
  double screenShake = 0.0;
  int? drillingHoleIndex;
  int drillAnimSequence = 0;
  String? pendingSmashPlateId;
  Offset? hammerTargetBoardPos;
  int hammerAnimSequence = 0;
  List<ScrewColor?>? sweepingHolesSnapshot;
  int broomAnimSequence = 0;
  final List<BoxCompleteEvent> pendingBoxStarEvents = [];
  int boxCompleteSequence = 0;

  /// Returns and clears queued box-completion star burst events for the UI overlay.
  List<BoxCompleteEvent> consumeBoxStarEvents() {
    if (pendingBoxStarEvents.isEmpty) return const [];
    final copy = List<BoxCompleteEvent>.from(pendingBoxStarEvents);
    pendingBoxStarEvents.clear();
    return copy;
  }

  // Booster Targeting & Level Status
  BoosterType? activeBoosterMode; // e.g., BoosterType.hammer
  LevelStatus status = LevelStatus.playing;
  int _collectedScrewsCount = 0;
  int _totalScrewsCount = 0;
  bool _isInitialized = false;
  final math.Random _rng = math.Random();

  bool get isInitialized => _isInitialized;

  int get progressPercent {
    if (_totalScrewsCount == 0) return 0;
    return ((_collectedScrewsCount / _totalScrewsCount) * 100).round().clamp(0, 100);
  }

  int get maxWaitingHoles => 7;
  bool get canDrillMoreHoles => waitingHoles.length < maxWaitingHoles;

  int getBoosterCount(BoosterType type) {
    switch (type) {
      case BoosterType.drill:
        return drillCount;
      case BoosterType.hammer:
        return hammerCount;
      case BoosterType.broom:
        return broomCount;
    }
  }

  /// Loads saved progress and boots the current level.
  Future<void> init({int? overrideStartLevel}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      currentLevel = overrideStartLevel ?? (prefs.getInt(_kLevel) ?? 1);
      highestLevel = prefs.getInt(_kHighestLevel) ?? currentLevel;
      coins = prefs.getInt(_kCoins) ?? 200;
      drillCount = prefs.getInt(_kDrills) ?? 0;
      hammerCount = prefs.getInt(_kHammers) ?? 1;
      broomCount = prefs.getInt(_kBrooms) ?? 1;
      soundEnabled = prefs.getBool(_kSound) ?? true;
      hapticsEnabled = prefs.getBool(_kHaptics) ?? true;
      selectedThemeId = prefs.getString(_kTheme) ?? 'classic';
      unlockedThemeIds
        ..clear()
        ..addAll(prefs.getStringList(_kThemesUnlocked) ?? const ['classic', 'night']);
      unlockedLevels.clear();
      for (final raw in prefs.getStringList(_kUnlockedLevels) ?? const <String>[]) {
        final lvl = int.tryParse(raw);
        if (lvl != null && lvl > 0) unlockedLevels.add(lvl);
      }
      unlockedTierIds
        ..clear()
        ..addAll(prefs.getStringList(_kUnlockedTiers) ?? const <String>[]);
      levelStars.clear();
      for (final entry in prefs.getStringList(_kStars) ?? const <String>[]) {
        final parts = entry.split(':');
        if (parts.length != 2) continue;
        final lvl = int.tryParse(parts[0]);
        final st = int.tryParse(parts[1]);
        if (lvl != null && st != null) levelStars[lvl] = st;
      }
      dailyStreak = prefs.getInt(_kStreak) ?? 0;
      lastDailyClaimKey = prefs.getString(_kLastDaily) ?? '';
      levelsWon = prefs.getInt(_kLevelsWon) ?? 0;

      SoundService.instance.soundEnabled = soundEnabled;
      SoundService.instance.hapticsEnabled = hapticsEnabled;
      SoundService.instance.init();
    } catch (_) {
      currentLevel = overrideStartLevel ?? 1;
    }
    ThemeRegistry.setActive(ThemeRegistry.byId(selectedThemeId));
    _isInitialized = true;
    loadLevel(currentLevel);
  }

  Future<void> _persist() async {
    meta.value++;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kLevel, currentLevel);
      await prefs.setInt(_kHighestLevel, highestLevel);
      await prefs.setInt(_kCoins, coins);
      await prefs.setInt(_kDrills, drillCount);
      await prefs.setInt(_kHammers, hammerCount);
      await prefs.setInt(_kBrooms, broomCount);
      await prefs.setBool(_kSound, soundEnabled);
      await prefs.setBool(_kHaptics, hapticsEnabled);
      await prefs.setString(_kTheme, selectedThemeId);
      await prefs.setStringList(_kThemesUnlocked, unlockedThemeIds.toList());
      await prefs.setStringList(
        _kUnlockedLevels,
        unlockedLevels.map((l) => l.toString()).toList(),
      );
      await prefs.setStringList(_kUnlockedTiers, unlockedTierIds.toList());
      await prefs.setStringList(
        _kStars,
        levelStars.entries.map((e) => '${e.key}:${e.value}').toList(),
      );
      await prefs.setInt(_kStreak, dailyStreak);
      await prefs.setString(_kLastDaily, lastDailyClaimKey);
      await prefs.setInt(_kLevelsWon, levelsWon);
    } catch (_) {}
  }

  /// Initializes all plates, screws, toolboxes, and waiting holes for [levelNumber].
  void loadLevel(int levelNumber) {
    SoundService.instance.stopLevelWin();
    currentLevel = levelNumber;

    levelDef = LevelGenerator.generate(levelNumber);
    plates = levelDef.plates.map((s) => GlassPlate(spec: s)).toList()
      ..sort((a, b) => a.spec.layer.compareTo(b.spec.layer));
    screws = levelDef.screws.map((s) => BoardScrew(spec: s)).toList();

    flyingScrews.clear();
    glassShards.clear();
    sparkles.clear();
    activeBoosterMode = null;
    status = LevelStatus.playing;
    screenShake = 0.0;
    drillingHoleIndex = null;
    pendingSmashPlateId = null;
    hammerTargetBoardPos = null;
    sweepingHolesSnapshot = null;
    pendingBoxStarEvents.clear();
    lastStars = 0;
    lastTierBonus = 0;
    lastLevelClearedTier = false;
    _peakWaitingUsed = 0;
    _boosterUsedThisLevel = false;
    _preClearedPerColor.clear();

    _totalScrewsCount = screws.length;
    _collectedScrewsCount = 0;

    // 5 waiting buffer holes initially
    waitingHoles = List<ScrewColor?>.filled(5, null, growable: true);

    // Build smart toolbox queue: count triplets per color, prioritizing accessible top-layer screws
    _buildSmartToolboxQueue();

    // 4 Toolbox Slots: first 2 unlocked & populated with staggered conveyor slide-in
    toolboxes = List.generate(4, (i) => ToolboxSlot(index: i, isLocked: i >= 2));
    for (int i = 0; i < 2; i++) {
      _assignNextColorToBox(toolboxes[i], startArrivalAt: i == 0 ? 0.0 : -0.22);
    }

    // Trigger initial physics check in case any plate starts with 1 screw
    for (final plate in plates) {
      _recomputePlatePhysics(plate);
    }

    _persist();
    notifyListeners();
  }

  void _buildSmartToolboxQueue() {
    _toolboxQueue.clear();
    final counts = <ScrewColor, int>{};
    final layerWeight = <ScrewColor, double>{};

    for (final s in screws) {
      counts[s.spec.color] = (counts[s.spec.color] ?? 0) + 1;
      final plate = _plateById(s.spec.plateId);
      final w = (plate?.spec.layer ?? 0).toDouble() + 1.0;
      layerWeight[s.spec.color] = (layerWeight[s.spec.color] ?? 0) + w;
    }

    // Create triplet entries sorted by highest accessibility (upper layers first)
    final colorOrder = counts.keys.toList()
      ..sort((a, b) => (layerWeight[b] ?? 0).compareTo(layerWeight[a] ?? 0));

    final remainingTriplets = <ScrewColor, int>{
      for (final c in colorOrder) c: ((counts[c] ?? 0) / 3).ceil(),
    };

    bool added = true;
    while (added) {
      added = false;
      for (final c in colorOrder) {
        final rem = remainingTriplets[c] ?? 0;
        if (rem > 0) {
          _toolboxQueue.add(c);
          remainingTriplets[c] = rem - 1;
          added = true;
        }
      }
    }
  }

  ScrewColor? _popNextToolboxColor() {
    if (_toolboxQueue.isEmpty) return null;

    // Smart pick: prefer a color that currently has an unblocked, unlocked screw on board or in waiting holes!
    final accessibleColors = <ScrewColor>{};
    for (final c in waitingHoles) {
      if (c != null) accessibleColors.add(c);
    }
    for (final s in screws) {
      if (s.isOnBoard && !isScrewBlocked(s) && !isScrewLocked(s)) {
        accessibleColors.add(s.spec.color);
      }
    }

    // Avoid duplicating a color already active in another toolbox if other accessible colors exist
    final activeColors = toolboxes
        .where((t) => !t.isLocked && t.color != null)
        .map((t) => t.color!)
        .toSet();

    for (int i = 0; i < _toolboxQueue.length; i++) {
      final candidate = _toolboxQueue[i];
      if (accessibleColors.contains(candidate) && !activeColors.contains(candidate)) {
        return _toolboxQueue.removeAt(i);
      }
    }
    for (int i = 0; i < _toolboxQueue.length; i++) {
      if (accessibleColors.contains(_toolboxQueue[i])) {
        return _toolboxQueue.removeAt(i);
      }
    }
    return _toolboxQueue.removeAt(0);
  }

  /// Assigns the next color from [_toolboxQueue] to [box] and reconciles any
  /// pre-cleared screws of that color (from Hammer/Broom/Revive).
  void _assignNextColorToBox(ToolboxSlot box, {double startArrivalAt = 0.0}) {
    while (true) {
      final nextColor = _popNextToolboxColor();
      box.color = nextColor;
      box.filledCount = 0;
      box.isCompleting = false;
      box.completionProgress = 0.0;
      box.lidSealed = false;
      box.starBurstFired = false;
      if (nextColor == null) {
        box.arrivalProgress = 1.0;
        box.arrivalAutoPulled = true;
        return;
      }

      final pre = _preClearedPerColor[nextColor] ?? 0;
      if (pre >= 3) {
        _preClearedPerColor[nextColor] = pre - 3;
        continue; // Entire triplet was already cleared by boosters
      }
      if (pre > 0) {
        box.filledCount = pre;
        _preClearedPerColor[nextColor] = 0;
      }
      box.arrivalProgress = startArrivalAt;
      box.arrivalAutoPulled = false;
      return;
    }
  }

  GlassPlate? _plateById(String id) {
    for (final p in plates) {
      if (p.spec.id == id) return p;
    }
    return null;
  }

  /// World position of a pinned screw (moves dynamically as its plate swings!).
  Offset getScrewWorldPos(BoardScrew screw) {
    final plate = _plateById(screw.spec.plateId);
    if (plate == null) return Offset.zero;
    return plate.localToWorld(screw.spec.localOffset);
  }

  /// True if [screw] is padlock-locked waiting for its paired key screw to be removed.
  bool isScrewLocked(BoardScrew screw) {
    final keyId = screw.spec.lockedByScrewId;
    if (keyId == null || !screw.isOnBoard) return false;
    for (final s in screws) {
      if (s.spec.id == keyId) {
        return s.isOnBoard;
      }
    }
    return false;
  }

  /// True if any active plate on a strictly higher layer covers this screw's center.
  bool isScrewBlocked(BoardScrew screw) {
    if (!screw.isOnBoard) return false;
    final owner = _plateById(screw.spec.plateId);
    if (owner == null || !owner.isActive) return false;

    final worldPos = owner.localToWorld(screw.spec.localOffset);
    for (final other in plates) {
      if (other.spec.id == owner.spec.id) continue;
      if (!other.isActive) continue;
      if (other.spec.layer > owner.spec.layer) {
        if (other.containsWorldPoint(worldPos, margin: 4.0)) {
          return true;
        }
      }
    }
    return false;
  }

  void _triggerKeyUnlockEffects(BoardScrew removedScrew) {
    if (!removedScrew.spec.isKey) return;
    for (final other in screws) {
      if (other.isOnBoard && other.spec.lockedByScrewId == removedScrew.spec.id) {
        other.unlockFlash = 1.0;
        _spawnSparkles(getScrewWorldPos(other), AppTheme.coinGold, count: 8);
      }
    }
  }

  /// Handles user tapping at [boardPoint] inside the 320x360 logical puzzle board.
  void handleBoardTap(Offset boardPoint) {
    if (status != LevelStatus.playing) return;

    // 1. If Hammer mode is active -> Smash the topmost glass plate at tap point!
    if (activeBoosterMode == BoosterType.hammer) {
      _handleHammerTap(boardPoint);
      return;
    }

    // 2. Normal Screw Tap -> Find topmost pinned screw within tap radius (26 logical units)
    BoardScrew? tappedScrew;
    int highestLayer = -999;
    double bestDist = 28.0;

    for (final s in screws) {
      if (!s.isOnBoard) continue;
      final plate = _plateById(s.spec.plateId);
      if (plate == null || !plate.isActive) continue;

      final pos = plate.localToWorld(s.spec.localOffset);
      final dist = (pos - boardPoint).distance;
      if (dist <= bestDist && plate.spec.layer >= highestLayer) {
        bestDist = dist;
        highestLayer = plate.spec.layer;
        tappedScrew = s;
      }
    }

    if (tappedScrew == null) return;
    tapScrew(tappedScrew);
  }

  /// Unscrews [screw] if unblocked and unlocked, cracking ice first if frozen,
  /// then routing it to a matching toolbox or waiting hole.
  bool tapScrew(BoardScrew screw) {
    if (status != LevelStatus.playing || !screw.isOnBoard) return false;
    if (screw.spec.plateId == pendingSmashPlateId) return false;

    if (isScrewBlocked(screw) || isScrewLocked(screw)) {
      screw.blockedShake = 1.0;
      SoundService.instance.playBlocked();
      notifyListeners();
      return false;
    }

    final worldPos = getScrewWorldPos(screw);

    // Legend Ice Screw: first tap cracks the frost layer!
    if (screw.isFrozen) {
      screw.iceLayers--;
      screw.unlockFlash = 1.0;
      SoundService.instance.playGlassShatter();
      _spawnSparkles(worldPos, const Color(0xFF7DD3FC), count: 8);
      notifyListeners();
      return true;
    }

    // Check matching active toolbox
    ToolboxSlot? targetBox;
    for (final box in toolboxes) {
      if (box.canAcceptScrew && box.color == screw.spec.color) {
        targetBox = box;
        break;
      }
    }

    if (targetBox != null) {
      screw.state = ScrewState.unscrewing;
      final holeIdx = targetBox.filledCount;
      targetBox.filledCount++;
      SoundService.instance.playUnscrew();
      _spawnSparkles(worldPos, screw.spec.color.fill, count: 6);
      _triggerKeyUnlockEffects(screw);

      flyingScrews.add(
        FlyingScrew(
          id: screw.spec.id,
          color: screw.spec.color,
          startBoardPos: worldPos,
          targetToolboxIndex: targetBox.index,
          targetToolboxHole: holeIdx,
        ),
      );

      final plate = _plateById(screw.spec.plateId);
      if (plate != null) _recomputePlatePhysics(plate);

      if (targetBox.filledCount >= 3) {
        targetBox.isCompleting = true;
        targetBox.completionProgress = 0.0;
        targetBox.lidSealed = false;
        targetBox.starBurstFired = false;
      }

      _collectedScrewsCount++;
      _checkWinCondition();
      notifyListeners();
      return true;
    }

    // Otherwise check for an empty waiting hole
    final emptyHoleIdx = waitingHoles.indexWhere((c) => c == null);
    if (emptyHoleIdx != -1) {
      screw.state = ScrewState.waitingHole;
      waitingHoles[emptyHoleIdx] = screw.spec.color;
      _peakWaitingUsed = math.max(
        _peakWaitingUsed,
        waitingHoles.where((c) => c != null).length,
      );
      SoundService.instance.playUnscrew();
      _spawnSparkles(worldPos, screw.spec.color.fill, count: 5);
      _triggerKeyUnlockEffects(screw);

      flyingScrews.add(
        FlyingScrew(
          id: screw.spec.id,
          color: screw.spec.color,
          startBoardPos: worldPos,
          targetWaitingHoleIndex: emptyHoleIdx,
        ),
      );

      final plate = _plateById(screw.spec.plateId);
      if (plate != null) _recomputePlatePhysics(plate);

      _checkLoseCondition();
      notifyListeners();
      return true;
    }

    // No space anywhere
    SoundService.instance.playBlocked();
    _checkLoseCondition();
    notifyListeners();
    return false;
  }

  /// Updates a plate's physics state after one of its screws is removed.
  void _recomputePlatePhysics(GlassPlate plate) {
    if (!plate.isActive) return;

    final remainingScrews = screws
        .where((s) => s.spec.plateId == plate.spec.id && s.isOnBoard)
        .toList();

    if (remainingScrews.length >= 2) {
      plate.state = PlatePhysicsState.fixed;
      plate.velocity = Offset.zero;
      plate.angularVelocity = 0.0;
    } else if (remainingScrews.length == 1) {
      // Becomes a realistic damped pendulum hanging from the 1 remaining screw!
      final pivotScrew = remainingScrews.first;
      plate.pivotLocal = pivotScrew.spec.localOffset;
      plate.pivotWorld = plate.localToWorld(pivotScrew.spec.localOffset);
      plate.state = PlatePhysicsState.swinging;

      // Compute natural hanging rest angle where center of mass sits directly below pivot
      final localToCenter = -pivotScrew.spec.localOffset;
      if (localToCenter.distance > 3.0) {
        final localAngle = math.atan2(localToCenter.dy, localToCenter.dx);
        plate.restPendulumAngle = math.pi / 2 - localAngle;
        // Small initial nudge for lively cartoon motion
        final diff = _normalizeAngle(plate.restPendulumAngle - plate.angle);
        plate.angularVelocity += diff.sign * 1.4;
      }
    } else {
      // 0 screws left -> Glass plate drops freely under gravity!
      plate.state = PlatePhysicsState.falling;
      plate.velocity = Offset((_rng.nextDouble() - 0.5) * 90, -45);
      plate.angularVelocity = (_rng.nextDouble() - 0.5) * 3.8;
      SoundService.instance.playGlassDrop();
    }
  }

  /// Called at 60 FPS by the gameplay screen ticker to advance physics & animations.
  void tick(double dt) {
    final clampedDt = dt.clamp(0.001, 0.05);
    bool changed = false;

    // 1. Decay screen shake
    if (screenShake > 0) {
      screenShake = (screenShake - clampedDt * 5.0).clamp(0.0, 1.0);
      changed = true;
    }

    // 2. Decay blocked screw shakes & unlock flashes
    for (final s in screws) {
      if (s.blockedShake > 0) {
        s.blockedShake = (s.blockedShake - clampedDt * 4.5).clamp(0.0, 1.0);
        changed = true;
      }
      if (s.unlockFlash > 0) {
        s.unlockFlash = (s.unlockFlash - clampedDt * 2.8).clamp(0.0, 1.0);
        changed = true;
      }
    }

    // 3. Advance Glass Plate 2D Physics (Pendulum Swing & Free-Fall Gravity)
    for (final plate in plates) {
      if (plate.state == PlatePhysicsState.swinging &&
          plate.pivotWorld != null &&
          plate.pivotLocal != null) {
        final diff = _normalizeAngle(plate.restPendulumAngle - plate.angle);
        if (diff.abs() > 0.004 || plate.angularVelocity.abs() > 0.008) {
          const gravityStiffness = 14.5;
          const damping = 3.2;
          final alpha = gravityStiffness * math.sin(diff) -
              damping * plate.angularVelocity;
          plate.angularVelocity += alpha * clampedDt;
          plate.angle += plate.angularVelocity * clampedDt;

          // Keep pivot world point pinned exactly to its screw!
          final cosA = math.cos(plate.angle);
          final sinA = math.sin(plate.angle);
          final pl = plate.pivotLocal!;
          final rotatedPivot = Offset(
            pl.dx * cosA - pl.dy * sinA,
            pl.dx * sinA + pl.dy * cosA,
          );
          plate.position = plate.pivotWorld! - rotatedPivot;
          changed = true;
        }
      } else if (plate.state == PlatePhysicsState.falling) {
        const gravity = 880.0;
        plate.velocity = Offset(
          plate.velocity.dx,
          plate.velocity.dy + gravity * clampedDt,
        );
        plate.position += plate.velocity * clampedDt;
        plate.angle += plate.angularVelocity * clampedDt;
        if (plate.position.dy > 420) {
          plate.state = PlatePhysicsState.removed;
          plate.opacity = 0.0;
        }
        changed = true;
      }
    }

    // 4. Advance Flying Screw animations
    if (flyingScrews.isNotEmpty) {
      bool playedDropThisFrame = false;
      for (int i = flyingScrews.length - 1; i >= 0; i--) {
        final f = flyingScrews[i];
        f.progress += clampedDt * 4.2;
        if (f.progress >= 1.0) {
          flyingScrews.removeAt(i);
          if (!playedDropThisFrame) {
            playedDropThisFrame = true;
            SoundService.instance.playScrewDrop();
          }
        }
      }
      changed = true;
    }

    // 5. Advance Toolbox 5-beat lifecycle (Lid close -> 3 Stars on lid -> Lift off + Exit -> New Box Slide-In)
    for (final box in toolboxes) {
      if (box.isCompleting) {
        box.completionProgress += clampedDt * 0.95;
        // Beat 1 -> 2 (0.30): 3D lid snaps shut -> play seal SFX, then 3 golden stars pop on lid!
        if (!box.lidSealed && box.completionProgress >= 0.30) {
          box.lidSealed = true;
          SoundService.instance.playBoxComplete();
        }
        // Beat 3 -> 4 (0.65): 3 triangle stars lift off to Star Badge while filled box exits!
        if (!box.starBurstFired && box.completionProgress >= 0.65) {
          box.starBurstFired = true;
          final completedColor = box.color ?? ScrewColor.values.first;
          boxCompleteSequence++;
          pendingBoxStarEvents.add(
            BoxCompleteEvent(
              sequence: boxCompleteSequence,
              slotIndex: box.index,
              color: completedColor,
              targetPercent: progressPercent,
            ),
          );
        }
        // Beat 5 (1.00): Filled box vanished -> slide in next queued color from the left!
        if (box.completionProgress >= 1.0) {
          if (!box.lidSealed) {
            box.lidSealed = true;
            SoundService.instance.playBoxComplete();
          }
          _assignNextColorToBox(box, startArrivalAt: 0.0);
          _checkWinCondition();
          _checkLoseCondition();
        }
        changed = true;
      } else if (box.isArriving) {
        // Smooth conveyor slide-in (~0.38s) with waiting-hole auto-pull right as the box docks
        box.arrivalProgress = (box.arrivalProgress + clampedDt * 2.65).clamp(-1.0, 1.0);
        if (!box.arrivalAutoPulled && box.arrivalProgress >= 0.72) {
          box.arrivalAutoPulled = true;
          _autoPullWaitingScrews();
          _checkWinCondition();
          _checkLoseCondition();
        }
        changed = true;
      }
    }

    // 6. Advance Glass Shards (Hammer Smash VFX)
    if (glassShards.isNotEmpty) {
      for (int i = glassShards.length - 1; i >= 0; i--) {
        final shard = glassShards[i];
        shard.velocity = Offset(shard.velocity.dx, shard.velocity.dy + 760 * clampedDt);
        shard.position += shard.velocity * clampedDt;
        shard.angle += shard.angularVelocity * clampedDt;
        shard.life -= clampedDt * 1.4;
        if (shard.life <= 0) glassShards.removeAt(i);
      }
      changed = true;
    }

    // 7. Advance Sparkle Particles
    if (sparkles.isNotEmpty) {
      for (int i = sparkles.length - 1; i >= 0; i--) {
        final sp = sparkles[i];
        sp.position += sp.velocity * clampedDt;
        sp.life -= clampedDt * 2.2;
        if (sp.life <= 0) sparkles.removeAt(i);
      }
      changed = true;
    }

    if (changed) notifyListeners();
  }

  /// Automatically moves any matching screws from Waiting Holes into newly active toolboxes.
  void _autoPullWaitingScrews() {
    bool movedAny = true;
    bool playedDrop = false;
    while (movedAny) {
      movedAny = false;
      for (int h = 0; h < waitingHoles.length; h++) {
        final holeColor = waitingHoles[h];
        if (holeColor == null) continue;

        for (final box in toolboxes) {
          if (box.canAcceptScrew && box.color == holeColor) {
            waitingHoles[h] = null;
            box.filledCount++;
            _collectedScrewsCount++;
            if (!playedDrop) {
              playedDrop = true;
              SoundService.instance.playScrewDrop();
            }
            if (box.filledCount >= 3) {
              box.isCompleting = true;
              box.completionProgress = 0.0;
              box.lidSealed = false;
              box.starBurstFired = false;
            }
            movedAny = true;
            break;
          }
        }
      }
    }
  }

  void _checkWinCondition() {
    if (status != LevelStatus.playing) return;
    final anyOnBoard = screws.any((s) => s.isOnBoard);
    final anyInWaiting = waitingHoles.any((c) => c != null);
    if (!anyOnBoard && !anyInWaiting) {
      status = LevelStatus.won;
      levelsWon++;
      lastStars = _computeStars();
      final isFirstClear = (levelStars[currentLevel] ?? 0) == 0;
      if (lastStars > (levelStars[currentLevel] ?? 0)) {
        levelStars[currentLevel] = lastStars;
      }
      coins += levelDef.rewardCoins;
      if (isFirstClear && LevelTierInfo.isTierEndLevel(currentLevel)) {
        lastLevelClearedTier = true;
        lastTierBonus = levelDef.tier.tierCompletionBonus;
        coins += lastTierBonus;
        if (levelDef.tier.index >= LevelTier.master.index) {
          hammerCount++;
        }
      } else if (isFirstClear && LevelTierInfo.isMilestone50(currentLevel)) {
        // 50-level campaign milestone chest (100, 150, 200, ..., 450)
        coins += 200;
        final cycle = (currentLevel ~/ 50) % 3;
        if (cycle == 0) {
          hammerCount++;
        } else if (cycle == 1) {
          broomCount++;
        } else {
          drillCount++;
        }
      }
      if (currentLevel < LevelTierInfo.maxCampaignLevel) {
        if (currentLevel == highestLevel) {
          highestLevel = currentLevel + 1;
        } else if (currentLevel > highestLevel) {
          unlockedLevels.add(currentLevel + 1);
        }
      }
      SoundService.instance.playLevelWin();
      _persist();
    }
  }

  void _checkLoseCondition() {
    if (status != LevelStatus.playing) return;
    // Wait while boxes are exiting or sliding in (new boxes can auto-pull waiting holes!)
    if (toolboxes.any((t) => t.isCompleting || t.isArriving)) return;

    final hasEmptyWaitingHole = waitingHoles.any((c) => c == null);
    if (hasEmptyWaitingHole) return;

    // Waiting holes are ALL full — check if ANY accessible screw on board matches an active box
    final activeColors = toolboxes
        .where((t) => t.canAcceptScrew && t.color != null)
        .map((t) => t.color!)
        .toSet();

    for (final s in screws) {
      if (s.isOnBoard &&
          !isScrewBlocked(s) &&
          !isScrewLocked(s) &&
          activeColors.contains(s.spec.color)) {
        return; // Player still has a valid move!
      }
    }

    status = LevelStatus.lost;
    notifyListeners();
  }

  // ==================== BOOSTERS ====================

  /// Unlocks one of the AD-locked extra toolbox slots (slot 2 or 3).
  void unlockExtraToolbox(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= toolboxes.length) return;
    final slot = toolboxes[slotIndex];
    if (!slot.isLocked) return;

    slot.isLocked = false;
    _assignNextColorToBox(slot);
    SoundService.instance.playBoxComplete();
    _autoPullWaitingScrews();
    _checkWinCondition();
    notifyListeners();
  }

  /// Uses Drill booster immediately to add +1 waiting hole and trigger the
  /// animated drilling-machine VFX on the newly added slot.
  bool useDrill() {
    if (drillCount <= 0 || !canDrillMoreHoles) return false;
    drillCount--;
    _boosterUsedThisLevel = true;
    waitingHoles.add(null);
    drillingHoleIndex = waitingHoles.length - 1;
    drillAnimSequence++;
    if (status == LevelStatus.lost) status = LevelStatus.playing;
    SoundService.instance.playDrill();
    _persist();
    notifyListeners();
    return true;
  }

  /// Called when the DrillHoleOverlay animation completes.
  void finishDrillAnimation() {
    if (drillingHoleIndex == null) return;
    drillingHoleIndex = null;
    notifyListeners();
  }

  /// Toggles Hammer glass-smash targeting mode.
  bool activateHammerMode() {
    if (hammerCount <= 0) return false;
    activeBoosterMode = BoosterType.hammer;
    SoundService.instance.playButtonTap();
    notifyListeners();
    return true;
  }

  void cancelBoosterMode() {
    activeBoosterMode = null;
    notifyListeners();
  }

  void _handleHammerTap(Offset boardPoint) {
    // Pick topmost active plate containing tap point
    GlassPlate? targetPlate;
    for (int i = plates.length - 1; i >= 0; i--) {
      final p = plates[i];
      if (p.isActive &&
          p.spec.id != pendingSmashPlateId &&
          p.containsWorldPoint(boardPoint, margin: 8.0)) {
        targetPlate = p;
        break;
      }
    }
    if (targetPlate == null) return;

    // If a previous smash was somehow still pending, finalize it cleanly first
    if (pendingSmashPlateId != null) {
      commitPendingHammerSmash();
    }

    hammerCount = math.max(0, hammerCount - 1);
    _boosterUsedThisLevel = true;
    activeBoosterMode = null;
    pendingSmashPlateId = targetPlate.spec.id;
    hammerTargetBoardPos = boardPoint;
    hammerAnimSequence++;

    _persist();
    notifyListeners();
  }

  /// Executes the actual glass smash at the exact impact frame of [HammerSmashOverlay].
  void commitPendingHammerSmash({bool notify = true}) {
    final plateId = pendingSmashPlateId;
    final hitPos = hammerTargetBoardPos;
    pendingSmashPlateId = null;
    hammerTargetBoardPos = null;
    if (plateId == null) return;

    final targetPlate = _plateById(plateId);
    if (targetPlate == null || !targetPlate.isActive) return;

    targetPlate.state = PlatePhysicsState.smashed;
    targetPlate.opacity = 0.0;
    screenShake = 1.0;

    // Collect/clear screws pinned directly to the smashed plate so no orphan screws remain!
    final plateScrews = screws
        .where((s) => s.spec.plateId == targetPlate.spec.id && s.isOnBoard)
        .toList();
    for (final s in plateScrews) {
      s.state = ScrewState.collected;
      s.iceLayers = 0;
      _collectedScrewsCount++;
      _triggerKeyUnlockEffects(s);
      _consumeOneFromQueueOrBox(s.spec.color);
    }

    _spawnGlassShards(targetPlate);
    _spawnSparkles(hitPos ?? targetPlate.position, Colors.white, count: 10);
    SoundService.instance.playGlassShatter();
    _autoPullWaitingScrews();
    _checkWinCondition();
    _persist();
    if (notify) notifyListeners();
  }

  /// Uses Broom booster to sweep & clear all screws currently sitting in Waiting Holes!
  bool useBroom() {
    if (broomCount <= 0) return false;
    final hasAny = waitingHoles.any((c) => c != null);
    if (!hasAny) return false;

    broomCount--;
    _boosterUsedThisLevel = true;
    // Capture visual snapshot before clearing so BroomSweepOverlay sweeps screws away progressively
    sweepingHolesSnapshot = List<ScrewColor?>.from(waitingHoles);
    broomAnimSequence++;
    for (int i = 0; i < waitingHoles.length; i++) {
      final c = waitingHoles[i];
      if (c != null) {
        waitingHoles[i] = null;
        _collectedScrewsCount++;
        _consumeOneFromQueueOrBox(c);
      }
    }
    if (status == LevelStatus.lost) status = LevelStatus.playing;
    SoundService.instance.playBroom();
    _checkWinCondition();
    _persist();
    notifyListeners();
    return true;
  }

  /// Called when [BroomSweepOverlay] finishes its sweep animation.
  void finishBroomAnimation() {
    if (sweepingHolesSnapshot == null) return;
    sweepingHolesSnapshot = null;
    notifyListeners();
  }

  void _consumeOneFromQueueOrBox(ScrewColor color) {
    // 1. Fill an active matching box first if available
    for (final box in toolboxes) {
      if (box.canAcceptScrew && box.color == color) {
        box.filledCount++;
        if (box.filledCount >= 3) {
          box.isCompleting = true;
          box.completionProgress = 0.0;
        }
        return;
      }
    }
    // 2. Otherwise track credit so future boxes of this color stay 100% balanced
    final nextCount = (_preClearedPerColor[color] ?? 0) + 1;
    if (nextCount >= 3) {
      _preClearedPerColor[color] = nextCount - 3;
      final qIdx = _toolboxQueue.indexOf(color);
      if (qIdx != -1) {
        _toolboxQueue.removeAt(qIdx);
      }
    } else {
      _preClearedPerColor[color] = nextCount;
    }
  }

  /// Purchases a booster using Coins or grants 1 free via Rewarded Ad.
  bool acquireBooster(BoosterType type, {required bool viaAd}) {
    if (!viaAd) {
      if (coins < type.coinCost) return false;
      coins -= type.coinCost;
    }

    switch (type) {
      case BoosterType.drill:
        drillCount++;
        break;
      case BoosterType.hammer:
        hammerCount++;
        break;
      case BoosterType.broom:
        broomCount++;
        break;
    }

    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
    return true;
  }

  /// Credits a purchased Shop Bundle or Coin Pack.
  void purchaseShopProduct(ShopProduct product) {
    coins += product.coins;
    drillCount += product.drills;
    hammerCount += product.hammers;
    broomCount += product.brooms;
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
  }

  /// Revives the player from Out-Of-Holes state (via Ad or Coins) by sweeping waiting holes.
  bool reviveLevel({required bool viaAd}) {
    if (!viaAd) {
      if (coins < 100) return false;
      coins -= 100;
    }

    // Clear 3 waiting holes or add a hole so player can continue smoothly
    _boosterUsedThisLevel = true;
    int cleared = 0;
    for (int i = 0; i < waitingHoles.length && cleared < 3; i++) {
      final c = waitingHoles[i];
      if (c != null) {
        waitingHoles[i] = null;
        _collectedScrewsCount++;
        _consumeOneFromQueueOrBox(c);
        cleared++;
      }
    }
    status = LevelStatus.playing;
    SoundService.instance.playBroom();
    _checkWinCondition();
    _persist();
    notifyListeners();
    return true;
  }

  void claimDoubleWinBonus() {
    coins += levelDef.rewardCoins;
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
  }

  void nextLevel() {
    loadLevel(currentLevel + 1);
  }

  void restartLevel() {
    loadLevel(currentLevel);
  }

  /// 3 stars: no booster/revive and peak waiting holes within the tier's target.
  /// 2 stars: at most 4 waiting holes used at once. Otherwise 1 star.
  int _computeStars() {
    if (!_boosterUsedThisLevel && _peakWaitingUsed <= levelDef.tier.threeStarMaxWaiting) {
      return 3;
    }
    if (_peakWaitingUsed <= 4) return 2;
    return 1;
  }

  // ==================== LEVEL & TIER UNLOCKS ====================

  /// Single source of truth for whether [level] can be played.
  bool isLevelUnlocked(int level) {
    if (level <= 1 || level <= highestLevel) return true;
    if (unlockedLevels.contains(level)) return true;
    final tier = LevelTierInfo.forLevel(level);
    return unlockedTierIds.contains(tier.name);
  }

  /// True if the player can already start [tier] (its first level is unlocked).
  bool isTierEntryUnlocked(LevelTier tier) => isLevelUnlocked(tier.startLevel);

  /// True if every chapter level of [tier] is unlocked.
  bool isTierFullyUnlocked(LevelTier tier) {
    if (unlockedTierIds.contains(tier.name)) return true;
    if (highestLevel >= tier.endLevel) return true;
    for (int l = tier.startLevel; l <= tier.endLevel; l++) {
      if (!isLevelUnlocked(l)) return false;
    }
    return true;
  }

  /// Total stars earned across the 500-level campaign (max 1500).
  int get totalCampaignStars {
    int sum = 0;
    for (final entry in levelStars.entries) {
      if (entry.key >= 1 && entry.key <= LevelTierInfo.maxCampaignLevel) {
        sum += entry.value.clamp(0, 3);
      }
    }
    return sum;
  }

  /// Number of distinct levels cleared in the 1-500 campaign.
  int get clearedCampaignLevels => levelStars.entries
      .where((e) => e.key >= 1 && e.key <= LevelTierInfo.maxCampaignLevel && e.value > 0)
      .length;

  /// All unlocked level numbers up to [maxLevel] in ascending order.
  List<int> getUnlockedLevelsList({int? maxLevel}) {
    int tierMax = 1;
    for (final t in LevelTier.values) {
      if (unlockedTierIds.contains(t.name) && t.endLevel > tierMax) {
        tierMax = t.endLevel;
      }
    }
    final upper = (maxLevel ??
            math.max(
              highestLevel,
              math.max(
                unlockedLevels.isEmpty ? 1 : unlockedLevels.reduce(math.max),
                tierMax,
              ),
            ))
        .clamp(1, LevelTierInfo.maxCampaignLevel);
    return [
      for (int l = 1; l <= upper; l++)
        if (isLevelUnlocked(l)) l,
    ];
  }

  /// Compact window of unlocked levels centered around [currentLevel] so the Pause
  /// quick-picker stays fast even when all 500 levels are unlocked.
  List<int> getUnlockedLevelsWindow({int radius = 12}) {
    final all = getUnlockedLevelsList();
    if (all.length <= radius * 2 + 1) return all;
    final idx = all.indexOf(currentLevel);
    if (idx == -1) {
      return all.take(radius * 2 + 1).toList();
    }
    final start = math.max(0, math.min(idx - radius, all.length - (radius * 2 + 1)));
    final end = math.min(all.length, start + radius * 2 + 1);
    return all.sublist(start, end);
  }

  /// Unlocks a single locked [level] using coins. Returns false if insufficient coins.
  bool unlockLevelWithCoins(int level) {
    if (isLevelUnlocked(level)) return true;
    final cost = LevelTierInfo.unlockCoinCostForLevel(level);
    if (coins < cost) return false;
    coins -= cost;
    unlockedLevels.add(level);
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
    return true;
  }

  /// Unlocks a single locked [level] via Rewarded Ad.
  bool unlockLevelViaAd(int level) {
    if (isLevelUnlocked(level)) return true;
    unlockedLevels.add(level);
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
    return true;
  }

  /// Unlocks the starting level of [tier] (e.g., Level 36 for Master, Level 56 for Legend).
  bool unlockTierEntry(LevelTier tier, {required bool viaAd}) {
    final start = tier.startLevel;
    if (isLevelUnlocked(start)) return true;
    return viaAd ? unlockLevelViaAd(start) : unlockLevelWithCoins(start);
  }

  /// Unlocks ALL chapter levels of [tier] at once using coins.
  bool unlockFullTierWithCoins(LevelTier tier) {
    if (isTierFullyUnlocked(tier)) return true;
    final cost = tier.fullTierUnlockCoins;
    if (coins < cost) return false;
    coins -= cost;
    unlockedTierIds.add(tier.name);
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
    return true;
  }

  /// Debug helper: unlocks all 10 campaign tiers (Levels 1-500).
  void unlockAllLevelsForDebug() {
    for (final t in LevelTier.values) {
      unlockedTierIds.add(t.name);
    }
    if (highestLevel < LevelTierInfo.maxCampaignLevel) {
      highestLevel = LevelTierInfo.maxCampaignLevel;
    }
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
  }

  /// Debug helper: resets unlocked progress back to Level 1.
  void resetProgressForDebug() {
    currentLevel = 1;
    highestLevel = 1;
    unlockedLevels.clear();
    unlockedTierIds.clear();
    levelStars.clear();
    levelsWon = 0;
    loadLevel(1);
  }

  // ==================== THEMES ====================

  ThemePack get activeTheme => ThemeRegistry.byId(selectedThemeId);

  bool isThemeUnlocked(ThemePack t) =>
      t.isFree ||
      unlockedThemeIds.contains(t.id) ||
      (t.unlockLevel > 0 &&
          (highestLevel >= t.unlockLevel || (levelStars[t.unlockLevel] ?? 0) > 0));

  /// Applies [id] if unlocked. Re-colours the whole app live.
  bool selectTheme(String id) {
    final t = ThemeRegistry.byId(id);
    if (!isThemeUnlocked(t)) return false;
    selectedThemeId = t.id;
    ThemeRegistry.setActive(t);
    _persist();
    notifyListeners();
    return true;
  }

  /// Buys a coin-priced theme and applies it.
  bool buyTheme(ThemePack t) {
    if (isThemeUnlocked(t) || t.unlockCoins <= 0 || coins < t.unlockCoins) {
      return false;
    }
    coins -= t.unlockCoins;
    unlockedThemeIds.add(t.id);
    SoundService.instance.playBoxComplete();
    return selectTheme(t.id);
  }

  // ==================== DAILY REWARD ====================

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Whole days since the last claim, or null if never claimed.
  int? _daysSinceLastClaim(DateTime now) {
    if (lastDailyClaimKey.isEmpty) return null;
    final last = DateTime.tryParse(lastDailyClaimKey);
    if (last == null) return null;
    return DateTime(now.year, now.month, now.day)
        .difference(DateTime(last.year, last.month, last.day))
        .inDays;
  }

  /// A claim is allowed on a new calendar day. Moving the phone clock
  /// backwards never allows an extra claim.
  bool canClaimDaily({DateTime? now}) {
    final diff = _daysSinceLastClaim(now ?? DateTime.now());
    return diff == null || diff >= 1;
  }

  /// Streak day (1..7) that is claimed next, or was claimed today.
  int nextDailyDay({DateTime? now}) {
    final diff = _daysSinceLastClaim(now ?? DateTime.now());
    if (diff == null) return 1;
    if (diff == 1) return (dailyStreak % 7) + 1;
    if (diff < 1) return dailyStreak.clamp(1, 7);
    return 1;
  }

  /// Claims today's reward. Returns the coins granted (0 if not claimable).
  int claimDaily({DateTime? now}) {
    final n = now ?? DateTime.now();
    if (!canClaimDaily(now: n)) return 0;
    final day = nextDailyDay(now: n);
    final reward = dailyRewards[day - 1];
    dailyStreak = day;
    coins += reward;
    if (day == 7) hammerCount++;
    lastDailyClaimKey = dayKey(n);
    SoundService.instance.playBoxComplete();
    _persist();
    notifyListeners();
    return reward;
  }

  void toggleSound(bool value) {
    soundEnabled = value;
    SoundService.instance.soundEnabled = value;
    _persist();
    notifyListeners();
  }

  void toggleHaptics(bool value) {
    hapticsEnabled = value;
    SoundService.instance.hapticsEnabled = value;
    _persist();
    notifyListeners();
  }

  void _spawnGlassShards(GlassPlate plate) {
    for (int i = 0; i < 16; i++) {
      final a = _rng.nextDouble() * math.pi * 2;
      final speed = 90 + _rng.nextDouble() * 210;
      glassShards.add(
        GlassShard(
          position: plate.position +
              Offset(
                (_rng.nextDouble() - 0.5) * plate.spec.size.width * 0.5,
                (_rng.nextDouble() - 0.5) * plate.spec.size.height * 0.5,
              ),
          velocity: Offset(math.cos(a) * speed, math.sin(a) * speed - 120),
          angle: _rng.nextDouble() * math.pi * 2,
          angularVelocity: (_rng.nextDouble() - 0.5) * 10,
          size: 10 + _rng.nextDouble() * 14,
          color: plate.spec.color,
        ),
      );
    }
  }

  void _spawnSparkles(Offset pos, Color color, {int count = 6}) {
    for (int i = 0; i < count; i++) {
      final a = (i * 2 * math.pi / count) + _rng.nextDouble() * 0.4;
      final speed = 45 + _rng.nextDouble() * 65;
      sparkles.add(
        SparkleParticle(
          position: pos,
          velocity: Offset(math.cos(a) * speed, math.sin(a) * speed),
          size: 4 + _rng.nextDouble() * 4,
          color: color,
        ),
      );
    }
  }

  double _normalizeAngle(double a) {
    double res = a;
    while (res > math.pi) {
      res -= math.pi * 2;
    }
    while (res < -math.pi) {
      res += math.pi * 2;
    }
    return res;
  }
}
