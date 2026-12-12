import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../dialogs/booster_modal.dart';
import '../dialogs/game_dialogs.dart';
import '../widgets/box_celebration_overlay.dart';
import '../widgets/broom_sweep_overlay.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import '../widgets/drill_hole_overlay.dart';
import '../widgets/hammer_smash_overlay.dart';
import '../widgets/puzzle_board_canvas.dart';
import 'shop_screen.dart';

/// Core Gameplay Screen matching Reference Screenshots 2, 3, 4 & 6.
class GameScreen extends StatefulWidget {
  final GameStore store;

  const GameScreen({super.key, required this.store});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  late final AnimationController _drillController;
  late final AnimationController _hammerController;
  late final AnimationController _broomController;
  late final AnimationController _winCelebrationController;
  Duration _lastTick = Duration.zero;
  LevelStatus _lastHandledStatus = LevelStatus.playing;
  int _lastDrillSeq = 0;
  int _lastHammerSeq = 0;
  int _lastBroomSeq = 0;
  int _lastBoxCompleteSeq = 0;
  int _lastLevelForStarReset = -1;
  bool _drillHapticHit1 = false;
  bool _drillHapticHit2 = false;
  bool _drillHapticPop = false;
  bool _hammerImpactCommitted = false;
  bool _broomHaptic1 = false;
  bool _broomHaptic2 = false;
  bool _broomHaptic3 = false;

  // Box lid -> 3 flying stars -> Star Progress Badge -> 100% Win Celebration state
  final List<StarBurstFlight> _starFlights = [];
  double _displayedStarFill = 0.0;
  double _targetStarFill = 0.0;
  double _starBadgePulse = 0.0;
  bool _showWinCelebration = false;
  bool _winDialogShownForCurrentWin = false;
  Offset _winBadgeCenter = const Offset(340, 48);

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _drillButtonKey = GlobalKey();
  final GlobalKey _hammerButtonKey = GlobalKey();
  final GlobalKey _broomButtonKey = GlobalKey();
  final GlobalKey _boardCanvasKey = GlobalKey();
  final GlobalKey _starBadgeKey = GlobalKey();
  final Map<int, GlobalKey> _toolboxKeys = {};
  final Map<int, GlobalKey> _waitingHoleKeys = {};
  Offset? _drillStartPos;
  Offset? _drillTargetPos;
  Offset? _hammerStartPos;
  Offset? _hammerTargetPos;
  Offset? _broomStartPos;
  Offset? _broomRowLeftPos;
  Offset? _broomRowRightPos;

  @override
  void initState() {
    super.initState();
    _lastDrillSeq = widget.store.drillAnimSequence;
    _lastHammerSeq = widget.store.hammerAnimSequence;
    _lastBroomSeq = widget.store.broomAnimSequence;
    _lastBoxCompleteSeq = widget.store.boxCompleteSequence;
    _lastLevelForStarReset = widget.store.currentLevel;
    _displayedStarFill = widget.store.progressPercent / 100.0;
    _targetStarFill = _displayedStarFill;
    _drillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )
      ..addListener(_onDrillAnimTick)
      ..addStatusListener(_onDrillAnimStatus);
    _hammerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )
      ..addListener(_onHammerAnimTick)
      ..addStatusListener(_onHammerAnimStatus);
    _broomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2250),
    )
      ..addListener(_onBroomAnimTick)
      ..addStatusListener(_onBroomAnimStatus);
    _winCelebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1550),
    )..addStatusListener(_onWinCelebrationStatus);
    widget.store.addListener(_onStoreChanged);
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
  }

  void _onWinCelebrationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _finishWinCelebrationAndShowDialog();
    }
  }

  void _finishWinCelebrationAndShowDialog() {
    if (!mounted || _winDialogShownForCurrentWin) return;
    if (widget.store.status != LevelStatus.won) {
      if (_showWinCelebration) {
        setState(() => _showWinCelebration = false);
      }
      return;
    }
    _winDialogShownForCurrentWin = true;
    _winCelebrationController.stop();
    setState(() => _showWinCelebration = false);
    LevelWinDialog.show(context, widget.store);
  }

  void _startWinCelebration() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.store.status != LevelStatus.won) return;
      final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      Offset badgeCenter = const Offset(340, 48);
      if (stackBox != null && stackBox.hasSize) {
        badgeCenter = Offset(stackBox.size.width - 38, 42);
        final badgeBox = _starBadgeKey.currentContext?.findRenderObject() as RenderBox?;
        if (badgeBox != null && badgeBox.hasSize) {
          badgeCenter = stackBox.globalToLocal(
            badgeBox.localToGlobal(badgeBox.size.center(Offset.zero)),
          );
        }
      }
      if (SoundService.instance.hapticsEnabled && !SoundService.instance.testSilentMode) {
        HapticFeedback.mediumImpact();
      }
      setState(() {
        _winBadgeCenter = badgeCenter;
        _targetStarFill = 1.0;
        _starBadgePulse = 1.0;
        _showWinCelebration = true;
      });
      _winCelebrationController.forward(from: 0.0);
    });
  }

  void _launchStarBurstForEvent(BoxCompleteEvent event) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (stackBox == null || !stackBox.hasSize) {
        setState(() {
          _targetStarFill = math.max(_targetStarFill, event.targetPercent / 100.0);
          _starBadgePulse = 1.0;
        });
        return;
      }

      Offset centerInStack(GlobalKey? key, Offset fallback) {
        if (key == null) return fallback;
        final box = key.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return fallback;
        return stackBox.globalToLocal(box.localToGlobal(box.size.center(Offset.zero)));
      }

      final s = stackBox.size;
      final slotFallbackX = s.width * (0.14 + event.slotIndex * 0.24);
      final slotBox = _toolboxKeys[event.slotIndex]?.currentContext?.findRenderObject() as RenderBox?;
      final slotSize = (slotBox != null && slotBox.hasSize) ? slotBox.size : const Size(82, 76);
      final start = (slotBox != null && slotBox.hasSize)
          ? stackBox.globalToLocal(slotBox.localToGlobal(slotBox.size.center(Offset.zero)))
          : Offset(slotFallbackX, s.height * 0.16);
      final target = centerInStack(
        _starBadgeKey,
        Offset(s.width - 38, 42),
      );

      if (SoundService.instance.hapticsEnabled && !SoundService.instance.testSilentMode) {
        HapticFeedback.lightImpact();
      }

      setState(() {
        _starFlights.add(
          StarBurstFlight(
            id: event.sequence,
            startPos: start,
            boxSize: slotSize,
            targetPos: target,
            targetPercent: event.targetPercent,
          ),
        );
      });
    });
  }

  void _onBroomAnimTick() {
    if (!SoundService.instance.hapticsEnabled || SoundService.instance.testSilentMode) {
      return;
    }
    final v = _broomController.value;
    if (!_broomHaptic1 && v >= 0.14) {
      _broomHaptic1 = true;
      HapticFeedback.selectionClick();
    } else if (!_broomHaptic2 && v >= 0.40) {
      _broomHaptic2 = true;
      HapticFeedback.selectionClick();
    } else if (!_broomHaptic3 && v >= 0.66) {
      _broomHaptic3 = true;
      HapticFeedback.selectionClick();
    }
  }

  void _onBroomAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      SoundService.instance.stopBroom();
      if (mounted) {
        setState(() {
          _broomStartPos = null;
          _broomRowLeftPos = null;
          _broomRowRightPos = null;
        });
      }
      widget.store.finishBroomAnimation();
    }
  }

  void _startBroomOverlay() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        widget.store.sweepingHolesSnapshot = null;
        return;
      }
      final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (stackBox == null || !stackBox.hasSize) {
        widget.store.finishBroomAnimation();
        return;
      }

      Offset centerInStack(GlobalKey? key, Offset fallback) {
        if (key == null) return fallback;
        final box = key.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return fallback;
        return stackBox.globalToLocal(box.localToGlobal(box.size.center(Offset.zero)));
      }

      final s = stackBox.size;
      final lastIdx = (widget.store.waitingHoles.length - 1).clamp(0, 6);
      final start = centerInStack(
        _broomButtonKey,
        Offset(s.width * 0.80, s.height * 0.86),
      );
      final left = centerInStack(
        _waitingHoleKeys[0],
        Offset(s.width * 0.30, s.height * 0.25),
      );
      final right = centerInStack(
        _waitingHoleKeys[lastIdx],
        Offset(s.width * 0.70, s.height * 0.25),
      );

      _broomHaptic1 = false;
      _broomHaptic2 = false;
      _broomHaptic3 = false;
      setState(() {
        _broomStartPos = start;
        _broomRowLeftPos = left;
        _broomRowRightPos = right;
      });
      _broomController.forward(from: 0.0);
    });
  }

  void _onHammerAnimTick() {
    if (!_hammerImpactCommitted &&
        _hammerController.value >= HammerSmashOverlay.impactT) {
      _hammerImpactCommitted = true;
      widget.store.commitPendingHammerSmash();
    }
  }

  void _onHammerAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (!_hammerImpactCommitted) {
        _hammerImpactCommitted = true;
        widget.store.commitPendingHammerSmash();
      }
      if (mounted) {
        setState(() {
          _hammerStartPos = null;
          _hammerTargetPos = null;
        });
      }
    }
  }

  void _startHammerOverlayForTarget(Offset boardHitPt) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        widget.store.commitPendingHammerSmash(notify: false);
        return;
      }
      final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (stackBox == null || !stackBox.hasSize) {
        widget.store.commitPendingHammerSmash();
        return;
      }
      final s = stackBox.size;

      // Start position: center of Hammer booster button (or fallback bottom-center)
      Offset start = Offset(s.width * 0.5, s.height * 0.86);
      final btnBox = _hammerButtonKey.currentContext?.findRenderObject() as RenderBox?;
      if (btnBox != null && btnBox.hasSize) {
        start = stackBox.globalToLocal(btnBox.localToGlobal(btnBox.size.center(Offset.zero)));
      }

      // Target position: exact pixel coordinate of boardHitPt inside PuzzleBoardCanvas
      Offset target = Offset(s.width * 0.5, s.height * 0.52);
      final boardBox = _boardCanvasKey.currentContext?.findRenderObject() as RenderBox?;
      if (boardBox != null && boardBox.hasSize) {
        final localInBoard = PuzzleBoardCanvas.boardToCanvasLocal(boardHitPt, boardBox.size);
        target = stackBox.globalToLocal(boardBox.localToGlobal(localInBoard));
      }

      _hammerImpactCommitted = false;
      setState(() {
        _hammerStartPos = start;
        _hammerTargetPos = target;
      });
      _hammerController.forward(from: 0.0);
    });
  }

  void _onDrillAnimTick() {
    if (!SoundService.instance.hapticsEnabled || SoundService.instance.testSilentMode) {
      return;
    }
    final v = _drillController.value;
    if (!_drillHapticHit1 && v >= 0.16) {
      _drillHapticHit1 = true;
      HapticFeedback.selectionClick();
    } else if (!_drillHapticHit2 && v >= 0.45) {
      _drillHapticHit2 = true;
      HapticFeedback.selectionClick();
    } else if (!_drillHapticPop && v >= 0.75) {
      _drillHapticPop = true;
      HapticFeedback.lightImpact();
    }
  }

  void _onDrillAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (mounted) {
        setState(() {
          _drillStartPos = null;
          _drillTargetPos = null;
        });
      }
      widget.store.finishDrillAnimation();
    }
  }

  void _startDrillOverlayForHole(int holeIndex) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (stackBox == null || !stackBox.hasSize) {
        widget.store.finishDrillAnimation();
        return;
      }

      Offset centerInStack(GlobalKey key, Offset fallback) {
        final box = key.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return fallback;
        final globalCenter = box.localToGlobal(box.size.center(Offset.zero));
        return stackBox.globalToLocal(globalCenter);
      }

      final s = stackBox.size;
      final start = centerInStack(
        _drillButtonKey,
        Offset(s.width * 0.2, s.height * 0.86),
      );
      final holeKey = _waitingHoleKeys[holeIndex];
      final target = holeKey != null
          ? centerInStack(holeKey, Offset(s.width * 0.72, s.height * 0.25))
          : Offset(s.width * 0.72, s.height * 0.25);

      _drillHapticHit1 = false;
      _drillHapticHit2 = false;
      _drillHapticPop = false;
      setState(() {
        _drillStartPos = start;
        _drillTargetPos = target;
      });
      _drillController.forward(from: 0.0);
    });
  }

  /// Freezes physics while the app is in the background (calls, home button).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    // Stay muted if another route covers this screen (TickerMode off).
    _ticker.muted = !active || !TickerMode.valuesOf(context).enabled;
    if (active) {
      _lastTick = Duration.zero;
    } else {
      SoundService.instance.stopDrill();
      SoundService.instance.stopBroom();
      SoundService.instance.stopLevelWin();
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    widget.store.tick(dt);

    // Advance active 3-star box-completion flights and smooth Star Badge fill/pulse
    final clampedDt = dt.clamp(0.001, 0.05);
    bool starUiDirty = false;

    if (_starFlights.isNotEmpty) {
      for (int f = _starFlights.length - 1; f >= 0; f--) {
        final flight = _starFlights[f];
        flight.elapsed += clampedDt;
        for (int i = 0; i < 3; i++) {
          if (!flight.landed[i] && flight.starProgress(i) >= 1.0) {
            flight.landed[i] = true;
            _starBadgePulse = 1.0;
            final goalFill = (flight.targetPercent / 100.0).clamp(0.0, 1.0);
            final stepFill = _targetStarFill + (goalFill - _targetStarFill) * ((i + 1) / 3.0);
            _targetStarFill = math.max(_targetStarFill, i == 2 ? goalFill : stepFill);
            SoundService.instance.playPop();
            if (SoundService.instance.hapticsEnabled && !SoundService.instance.testSilentMode) {
              HapticFeedback.selectionClick();
            }
          }
        }
        if (flight.isFinished) {
          _starFlights.removeAt(f);
        }
      }
      starUiDirty = true;
    }

    if (_starBadgePulse > 0) {
      _starBadgePulse = (_starBadgePulse - clampedDt * 3.4).clamp(0.0, 1.0);
      starUiDirty = true;
    }

    final fillDiff = _targetStarFill - _displayedStarFill;
    if (fillDiff.abs() > 0.002) {
      _displayedStarFill += fillDiff * (clampedDt * 6.5).clamp(0.0, 1.0);
      starUiDirty = true;
    } else if (_displayedStarFill != _targetStarFill) {
      _displayedStarFill = _targetStarFill;
      starUiDirty = true;
    }

    if (starUiDirty && mounted) {
      setState(() {});
    }
  }

  void _onStoreChanged() {
    // Detect level load or restart to reset star animations cleanly
    final storePct = widget.store.progressPercent;
    if (widget.store.currentLevel != _lastLevelForStarReset ||
        (widget.store.status == LevelStatus.playing &&
            storePct == 0 &&
            (_displayedStarFill > 0.02 || _starFlights.isNotEmpty || _showWinCelebration))) {
      _lastLevelForStarReset = widget.store.currentLevel;
      _starFlights.clear();
      _displayedStarFill = storePct / 100.0;
      _targetStarFill = _displayedStarFill;
      _starBadgePulse = 0.0;
      _showWinCelebration = false;
      _winDialogShownForCurrentWin = false;
      _winCelebrationController.stop();
      _winCelebrationController.reset();
    } else {
      // Keep target fill synced when no box is currently sealing or flying stars
      final hasPendingBoxFlight =
          _starFlights.isNotEmpty || widget.store.toolboxes.any((b) => b.isCompleting);
      if (!hasPendingBoxFlight) {
        _targetStarFill = storePct / 100.0;
      }
    }

    if (widget.store.boxCompleteSequence != _lastBoxCompleteSeq) {
      _lastBoxCompleteSeq = widget.store.boxCompleteSequence;
      for (final ev in widget.store.consumeBoxStarEvents()) {
        _launchStarBurstForEvent(ev);
      }
    }

    if (widget.store.drillAnimSequence != _lastDrillSeq) {
      _lastDrillSeq = widget.store.drillAnimSequence;
      final holeIdx = widget.store.drillingHoleIndex;
      if (holeIdx != null) {
        _startDrillOverlayForHole(holeIdx);
      }
    }

    if (widget.store.hammerAnimSequence != _lastHammerSeq) {
      _lastHammerSeq = widget.store.hammerAnimSequence;
      final hitPos = widget.store.hammerTargetBoardPos;
      if (hitPos != null) {
        _startHammerOverlayForTarget(hitPos);
      }
    }

    if (widget.store.broomAnimSequence != _lastBroomSeq) {
      _lastBroomSeq = widget.store.broomAnimSequence;
      if (widget.store.sweepingHolesSnapshot != null) {
        _startBroomOverlay();
      }
    }

    final status = widget.store.status;
    if (status != _lastHandledStatus) {
      _lastHandledStatus = status;
      if (status == LevelStatus.won) {
        _winDialogShownForCurrentWin = false;
        _startWinCelebration();
      } else if (status == LevelStatus.lost) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) LevelFailedDialog.show(context, widget.store);
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SoundService.instance.stopDrill();
    SoundService.instance.stopBroom();
    SoundService.instance.stopLevelWin();
    if (!_hammerImpactCommitted && widget.store.pendingSmashPlateId != null) {
      _hammerImpactCommitted = true;
      widget.store.commitPendingHammerSmash(notify: false);
    }
    _winCelebrationController.dispose();
    _broomController.dispose();
    _hammerController.dispose();
    _drillController.dispose();
    _ticker.dispose();
    widget.store.removeListener(_onStoreChanged);
    widget.store.drillingHoleIndex = null;
    widget.store.sweepingHolesSnapshot = null;
    widget.store.pendingBoxStarEvents.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final showDrillOverlay =
            _drillStartPos != null && _drillTargetPos != null && _drillController.isAnimating;
        final showHammerOverlay =
            _hammerStartPos != null && _hammerTargetPos != null && _hammerController.isAnimating;
        final showBroomOverlay = _broomStartPos != null &&
            _broomRowLeftPos != null &&
            _broomRowRightPos != null &&
            _broomController.isAnimating;

        return Scaffold(
          backgroundColor: AppTheme.boardCreamBg,
          body: Stack(
            key: _stackKey,
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // 1. Top Navigation Header (Pause | LEVEL X | Shop Cart | Progress Star %)
                    _buildTopBar(context),
                    const SizedBox(height: 8),

                    // 2. Top 4 Screw Toolboxes Row (2 Active Colored + 2 Yellow AD-Locked)
                    _buildToolboxesRow(context),
                    const SizedBox(height: 12),

                    // 3. Waiting / Buffer Holes Row (5 grey holes, up to 7 via Drill)
                    _buildWaitingHolesRow(),

                    // Optional tier/boss mechanic hint pill (Master Keys / Legend Ice / Boss)
                    if (widget.store.levelDef.mechanicHint != null)
                      _buildMechanicHintPill(widget.store.levelDef),

                    // 4. Center Layered Glass Physics & Screw Canvas
                    Expanded(
                      child: PuzzleBoardCanvas(
                        key: _boardCanvasKey,
                        store: widget.store,
                      ),
                    ),

                    // 5. Bottom Boosters Bar OR Hammer Targeting Banner (Screenshot 6)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: widget.store.activeBoosterMode == BoosterType.hammer
                          ? _buildHammerTargetBanner()
                          : _buildBoostersRow(context),
                    ),

                    // 6. Safe Bottom Ad Banner Strip
                    _buildBannerAdStrip(context),
                  ],
                ),
              ),
              if (showDrillOverlay)
                Positioned.fill(
                  child: DrillHoleOverlay(
                    key: const Key('drill_hole_overlay'),
                    progress: _drillController,
                    startPos: _drillStartPos!,
                    targetPos: _drillTargetPos!,
                  ),
                ),
              if (showHammerOverlay)
                Positioned.fill(
                  child: HammerSmashOverlay(
                    key: const Key('hammer_smash_overlay'),
                    progress: _hammerController,
                    startPos: _hammerStartPos!,
                    targetPos: _hammerTargetPos!,
                  ),
                ),
              if (showBroomOverlay)
                Positioned.fill(
                  child: BroomSweepOverlay(
                    key: const Key('broom_sweep_overlay'),
                    progress: _broomController,
                    startPos: _broomStartPos!,
                    rowLeftPos: _broomRowLeftPos!,
                    rowRightPos: _broomRowRightPos!,
                    holeCount: widget.store.waitingHoles.length,
                  ),
                ),
              if (_starFlights.isNotEmpty)
                Positioned.fill(
                  child: FlyingStarsOverlay(
                    key: const Key('flying_stars_overlay'),
                    flights: _starFlights,
                  ),
                ),
              if (_showWinCelebration)
                Positioned.fill(
                  child: LevelCompleteCelebrationOverlay(
                    key: const Key('level_complete_celebration_overlay'),
                    progress: _winCelebrationController,
                    badgeCenter: _winBadgeCenter,
                    levelNumber: widget.store.currentLevel,
                    starsEarned: widget.store.lastStars.clamp(1, 3),
                    onTapSkip: () {
                      if (_winCelebrationController.value >= 0.35) {
                        SoundService.instance.playButtonTap();
                        _finishWinCelebrationAndShowDialog();
                      }
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final displayPct = (_displayedStarFill * 100.0).round().clamp(0, 100);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Row(
        children: [
          // Pause Button (||)
          GestureDetector(
            key: const Key('pause_button'),
            onTap: () async {
              SoundService.instance.playButtonTap();
              SoundService.instance.stopDrill();
              SoundService.instance.stopBroom();
              _ticker.muted = true; // real pause: physics stops
              await PauseSettingsDialog.show(context, widget.store);
              if (!mounted) return;
              _lastTick = Duration.zero;
              _ticker.muted = false;
            },
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.pause_rounded,
                  size: 32,
                  color: Color(0xFF474E59),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),

          // Center LEVEL X + Tier Badge & Level Name
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedGameText(
                  'LEVEL ${widget.store.currentLevel}',
                  fontSize: 21,
                  strokeWidth: 4.0,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Container(
                        key: Key('game_tier_badge_${widget.store.levelDef.tier.name}'),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.store.levelDef.tier.topColor,
                              widget.store.levelDef.tier.bottomColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.outlineDark, width: 1.4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.store.levelDef.isBoss
                                  ? Icons.workspace_premium_rounded
                                  : widget.store.levelDef.tier.icon,
                              size: 11,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                widget.store.levelDef.isBoss
                                    ? '${widget.store.levelDef.tier.label} BOSS'
                                    : widget.store.levelDef.tier.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.2,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        widget.store.levelDef.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF5A5248),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3D Shop Cart Button
          GestureDetector(
            key: const Key('shop_button'),
            onTap: () {
              SoundService.instance.playButtonTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ShopScreen(store: widget.store),
                ),
              );
            },
            child: Container(
              width: 44,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFEE80), Color(0xFFFFCA28)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppTheme.outlineDark, width: 2.2),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFFB37400),
                    offset: Offset(0, 3.5),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    offset: const Offset(0, 5),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 2.5,
                    left: 6,
                    right: 6,
                    height: 9,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const Center(
                    child: Icon(
                      Icons.shopping_cart_rounded,
                      color: Color(0xFFE53946),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Progress Star Badge (0% -> 100% bottom-to-top golden fill + star landing bounce)
          KeyedSubtree(
            key: _starBadgeKey,
            child: StarProgressBadge(
              key: const Key('star_progress_badge'),
              displayPercent: displayPct,
              fillFraction: _displayedStarFill,
              landingPulse: _starBadgePulse,
              isFull: displayPct >= 100 || widget.store.status == LevelStatus.won,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolboxesRow(BuildContext context) {
    return ClipRect(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 9),
        child: Row(
          children: [
            for (int i = 0; i < widget.store.toolboxes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _buildToolboxSlot(context, widget.store.toolboxes[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildToolboxSlot(BuildContext context, ToolboxSlot slot) {
    if (slot.isLocked) {
      return GestureDetector(
        key: Key('locked_toolbox_${slot.index}'),
        onTap: () async {
          SoundService.instance.playButtonTap();
          final ok = await RewardedAdDialog.show(
            context,
            rewardLabel: 'Extra Toolbox',
          );
          if (ok == true) {
            widget.store.unlockExtraToolbox(slot.index);
          }
        },
        child: AspectRatio(
          aspectRatio: 1.08,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(AppTheme.boosterYellowTop, Colors.white, 0.16)!,
                  AppTheme.boosterYellowTop,
                  AppTheme.boosterYellowBottom,
                ],
                stops: const [0.0, 0.45, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.boosterYellowBorder, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(AppTheme.boosterYellowBorder, Colors.black, 0.18)!,
                  offset: const Offset(0, 5.0),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  offset: const Offset(0, 7.0),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Stack(
              children: [
                // 3D glossy top highlight bar
                Positioned(
                  left: 7,
                  right: 7,
                  top: 3.5,
                  height: 11,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.52),
                          Colors.white.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // 3D embossed '+' icon with subtle drop shadow
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, 1.8),
                        child: Icon(
                          Icons.add_rounded,
                          size: 38,
                          color: Colors.white.withValues(alpha: 0.42),
                        ),
                      ),
                      const Icon(
                        Icons.add_rounded,
                        size: 38,
                        color: Color(0xFF6B5310),
                      ),
                    ],
                  ),
                ),
                // Raised 3D green 'AD' pill badge
                Positioned(
                  right: 5,
                  bottom: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF56D431), Color(0xFF2DA81A)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF19660E), width: 1.4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF19660E),
                          offset: Offset(0, 1.8),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const Text(
                      'AD',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Active unlocked toolbox (or empty if queue finished)
    final color = slot.color;
    if (color == null) {
      return AspectRatio(
        aspectRatio: 1.08,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.boardCreamDark.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFCBBBA0),
              width: 2,
            ),
          ),
          child: const Center(
            child: Icon(Icons.check_circle_rounded, color: Color(0xFF68B659), size: 28),
          ),
        ),
      );
    }

    final slotKey = _toolboxKeys.putIfAbsent(slot.index, () => GlobalKey());
    final p = slot.completionProgress.clamp(0.0, 1.0);

    return KeyedSubtree(
      key: slotKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : 86.0;

          double translateX = 0.0;
          double translateY = 0.0;
          double rotation = 0.0;
          double scaleX = 1.0;
          double scaleY = 1.0;
          double opacityAnim = 1.0;

          if (slot.isCompleting) {
            if (p >= 0.24 && p <= 0.44) {
              // Beat 1-2: Tactile lid-seal pop right as the 3D cover snaps shut
              final sealT = ((p - 0.24) / 0.20).clamp(0.0, 1.0);
              final bump = math.sin(sealT * math.pi) * 0.068;
              scaleX = 1.0 + bump;
              scaleY = 1.0 - bump * 0.55;
            } else if (p > ToolboxLidCover.starLiftOffT) {
              // Beat 4: Filled closed box smoothly glides up-left, tilts & vanishes cleanly
              final exitT = ((p - ToolboxLidCover.starLiftOffT) /
                      (1.0 - ToolboxLidCover.starLiftOffT))
                  .clamp(0.0, 1.0);
              final exitEase = Curves.easeInCubic.transform(exitT);
              translateX = -exitEase * (slotW * 0.28);
              translateY = -exitEase * 18.0;
              rotation = -exitEase * 0.14;
              scaleX = 1.0 - exitEase * 0.36;
              scaleY = 1.0 - exitEase * 0.36;
              opacityAnim = (1.0 - ((p - 0.72) / 0.28).clamp(0.0, 1.0)).clamp(0.0, 1.0);
            }
          } else if (slot.isArriving) {
            // Beat 5: New colored 3D toolbox slides in smoothly from the left conveyor!
            if (slot.arrivalProgress <= 0.0) {
              translateX = -(slotW * 1.18);
              opacityAnim = 0.0;
            } else {
              final a = slot.arrivalProgress.clamp(0.0, 1.0);
              final slideT = Curves.easeOutCubic.transform(a);
              final settleT = a > 0.72 ? ((a - 0.72) / 0.28).clamp(0.0, 1.0) : 0.0;
              final dockOvershoot = math.sin(settleT * math.pi) * 4.5;
              final slideDist = slot.index == 0 ? slotW * 1.18 : slotW * 0.84;

              translateX = -(1.0 - slideT) * slideDist + dockOvershoot;
              translateY = -math.sin(slideT * math.pi) * 4.2;
              rotation = -(1.0 - slideT) * 0.068;

              final entryScale = 0.90 + 0.10 * slideT;
              final cushionSquash = math.sin(settleT * math.pi) * 0.045;
              scaleX = entryScale * (1.0 - cushionSquash);
              scaleY = entryScale * (1.0 + cushionSquash);

              // Slot 0 peeks in solidly from left screen edge; right slots fade smoothly into lane
              opacityAnim = (slot.index == 0 ? a * 4.2 : a * 2.4).clamp(0.0, 1.0);
            }
          }

          return Opacity(
            opacity: opacityAnim,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translateByDouble(translateX, translateY, 0.0, 1.0)
                ..rotateZ(rotation)
                ..scaleByDouble(scaleX, scaleY, 1.0, 1.0),
              child: AspectRatio(
                aspectRatio: 1.08,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Container(
                        padding: const EdgeInsets.all(5.5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color.lerp(color.fill, Colors.white, 0.22)!,
                              color.fill,
                              Color.lerp(color.fill, color.darkRim, 0.22)!,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color.darkRim, width: 2.5),
                          boxShadow: [
                            // Solid 3D extruded colored bottom wall
                            BoxShadow(
                              color: color.darkRim,
                              offset: const Offset(0, 5.2),
                              blurRadius: 0,
                            ),
                            // Soft ambient drop shadow beneath box
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.20),
                              offset: const Offset(0, 7.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Container(
                          // Recessed 3D inner cavity with top inner shadow gradient
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFD5DCE4), Color(0xFFEDF1F6), Color(0xFFFFFFFF)],
                              stops: [0.0, 0.28, 1.0],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: color.darkRim.withValues(alpha: 0.35),
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Top center hole (slot 0)
                              _buildToolboxHole(color, filled: slot.filledCount >= 1),
                              const SizedBox(height: 5),
                              // Bottom two holes (slots 1 & 2)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildToolboxHole(color, filled: slot.filledCount >= 2),
                                  const SizedBox(width: 9),
                                  _buildToolboxHole(color, filled: slot.filledCount >= 3),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (slot.isCompleting)
                      Positioned.fill(
                        child: ToolboxLidCover(
                          key: Key('toolbox_lid_${slot.index}'),
                          color: color,
                          progress: p,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildToolboxHole(ScrewColor color, {required bool filled}) {
    if (filled) {
      return ScrewHeadWidget(color: color, size: 19);
    }
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(0.25, 0.30),
          radius: 0.90,
          colors: [
            AppTheme.holeEmpty,
            Color.lerp(AppTheme.holeEmpty, AppTheme.holeInnerShadow, 0.72)!,
          ],
        ),
        border: Border.all(
          color: AppTheme.holeInnerShadow.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.75),
            offset: const Offset(0, 1.2),
            blurRadius: 0.5,
          ),
        ],
      ),
    );
  }

  Widget _buildMechanicHintPill(LevelDefinition def) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
      child: Container(
        key: const Key('mechanic_hint_pill'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: def.tier.topColor.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: def.tier.bottomColor.withValues(alpha: 0.7),
            width: 1.6,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(def.tier.icon, size: 15, color: def.tier.bottomColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                def.mechanicHint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.outlineDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitingHolesRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < widget.store.waitingHoles.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            _buildWaitingHoleSlot(i, widget.store.waitingHoles[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildWaitingHoleSlot(int index, ScrewColor? screwColor) {
    final slotKey = _waitingHoleKeys.putIfAbsent(index, GlobalKey.new);
    final holeWidget = _buildWaitingHole(screwColor);

    if (index == widget.store.drillingHoleIndex) {
      return KeyedSubtree(
        key: slotKey,
        child: AnimatedBuilder(
          animation: _drillController,
          builder: (_, child) {
            final scale = _drillController.isAnimating
                ? DrillHoleOverlay.holeCarveScale(_drillController.value)
                : 0.0;
            return Transform.scale(scale: scale, child: child);
          },
          child: holeWidget,
        ),
      );
    }

    // Progressive Broom sweep: keep snapshot screw visible until bristles sweep past this slot
    final snapshot = widget.store.sweepingHolesSnapshot;
    if (snapshot != null &&
        index < snapshot.length &&
        snapshot[index] != null &&
        screwColor == null &&
        _broomController.isAnimating) {
      final snapColor = snapshot[index]!;
      final total = widget.store.waitingHoles.length;
      return KeyedSubtree(
        key: slotKey,
        child: AnimatedBuilder(
          animation: _broomController,
          builder: (_, _) {
            final sScale = BroomSweepOverlay.holeScrewScale(
              index,
              total,
              _broomController.value,
            );
            if (sScale <= 0.01) return _buildWaitingHole(null);
            return Stack(
              alignment: Alignment.center,
              children: [
                _buildWaitingHole(null),
                Transform.scale(
                  scale: sScale,
                  child: ScrewHeadWidget(color: snapColor, size: 22),
                ),
              ],
            );
          },
        ),
      );
    }

    return KeyedSubtree(key: slotKey, child: holeWidget);
  }

  Widget _buildWaitingHole(ScrewColor? screwColor) {
    if (screwColor != null) {
      return ScrewHeadWidget(color: screwColor, size: 22);
    }
    return Container(
      width: 21,
      height: 21,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(0.28, 0.32),
          radius: 0.90,
          colors: [
            AppTheme.holeEmpty,
            Color.lerp(AppTheme.holeEmpty, AppTheme.holeInnerShadow, 0.80)!,
          ],
        ),
        border: Border.all(
          color: AppTheme.holeInnerShadow.withValues(alpha: 0.75),
          width: 1.7,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.65),
            offset: const Offset(0, 1.5),
            blurRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildBoostersRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        KeyedSubtree(
          key: _drillButtonKey,
          child: _buildBoosterButton(
            context,
            type: BoosterType.drill,
            icon: const DrillBoosterIcon(size: 40),
            count: widget.store.drillCount,
            onTap: () => _onBoosterTap(context, BoosterType.drill),
          ),
        ),
        KeyedSubtree(
          key: _hammerButtonKey,
          child: _buildBoosterButton(
            context,
            type: BoosterType.hammer,
            icon: const HammerBoosterIcon(size: 40),
            count: widget.store.hammerCount,
            onTap: () => _onBoosterTap(context, BoosterType.hammer),
          ),
        ),
        KeyedSubtree(
          key: _broomButtonKey,
          child: _buildBoosterButton(
            context,
            type: BoosterType.broom,
            icon: const BroomBoosterIcon(size: 40),
            count: widget.store.broomCount,
            onTap: () => _onBoosterTap(context, BoosterType.broom),
          ),
        ),
      ],
    );
  }

  Widget _buildBoosterButton(
    BuildContext context, {
    required BoosterType type,
    required Widget icon,
    required int count,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: Key('booster_${type.name}'),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 88,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(AppTheme.boosterYellowTop, Colors.white, 0.16)!,
                  AppTheme.boosterYellowTop,
                  AppTheme.boosterYellowBottom,
                ],
                stops: const [0.0, 0.45, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.boosterYellowBorder, width: 2.4),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(AppTheme.boosterYellowBorder, Colors.black, 0.20)!,
                  offset: const Offset(0, 5.0),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  offset: const Offset(0, 7.0),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 8,
                  right: 8,
                  top: 3.5,
                  height: 11,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.50),
                          Colors.white.withValues(alpha: 0.04),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                Center(child: icon),
              ],
            ),
          ),

          // Raised 3D Top-Right Badge: Green '+' if count == 0, White Number Pill if count > 0
          Positioned(
            top: -8,
            right: -6,
            child: count <= 0
                ? Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4BE064), Color(0xFF1EA83A)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF145E24), width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF145E24),
                          offset: Offset(0, 2.2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  )
                : Container(
                    constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFE7ECF3)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.outlineDark, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF8C96A6),
                          offset: Offset(0, 2.2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: AppTheme.outlineDark,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Active Hammer Targeting Instruction Pill (Matches Reference Screenshot 6!)
  Widget _buildHammerTargetBanner() {
    return Container(
      key: const Key('hammer_target_banner'),
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.outlineDark, width: 2.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const HammerBoosterIcon(size: 38),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Tap on glass to smash',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppTheme.outlineDark,
              ),
            ),
          ),
          GestureDetector(
            key: const Key('cancel_hammer_button'),
            onTap: () {
              SoundService.instance.playButtonTap();
              widget.store.cancelBoosterMode();
            },
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFECEFF3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close_rounded, size: 20, color: AppTheme.outlineDark),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onBoosterTap(BuildContext context, BoosterType type) async {
    SoundService.instance.playButtonTap();
    final count = widget.store.getBoosterCount(type);

    if (count <= 0) {
      await BoosterPurchaseModal.show(
        context,
        store: widget.store,
        boosterType: type,
      );
      return;
    }

    switch (type) {
      case BoosterType.drill:
        if (!widget.store.canDrillMoreHoles) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Maximum extra holes reached!')),
          );
          return;
        }
        widget.store.useDrill();
        break;
      case BoosterType.hammer:
        widget.store.activateHammerMode();
        break;
      case BoosterType.broom:
        final swept = widget.store.useBroom();
        if (!swept && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No screws in waiting holes to sweep!')),
          );
        }
        break;
    }
  }

  Widget _buildBannerAdStrip(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: bottomPad),
      color: const Color(0xFFE6DCC4),
      child: Container(
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD5C8AA)),
        ),
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'AD BANNER SPACE — READY FOR ADMOB',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9C9282),
                letterSpacing: 0.7,
              ),
            ),
            SizedBox(height: 1),
            Text(
              'OnScrewNuts • $kDeveloperCreditText',
              key: Key('game_developer_credit'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5D4A35),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
