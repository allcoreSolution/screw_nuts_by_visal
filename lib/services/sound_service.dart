import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Plays tactile ASMR sound effects and haptic feedback for OnScrewNuts.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool soundEnabled = true;
  bool hapticsEnabled = true;
  bool testSilentMode = false;

  final List<AudioPlayer> _pool = [];
  AudioPlayer? _drillPlayer;
  AudioPlayer? _broomPlayer;
  int _poolIdx = 0;
  bool _initialized = false;

  void _ensureInit() {
    if (_initialized || testSilentMode) return;
    _initialized = true;
    try {
      for (int i = 0; i < 4; i++) {
        final player = AudioPlayer();
        player.setReleaseMode(ReleaseMode.stop);
        _pool.add(player);
      }
      _drillPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      _broomPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      debugPrint('[SOUND] Init skipped: $e');
    }
  }

  Future<void> _play(String fileName, {double volume = 0.75}) async {
    if (!soundEnabled || testSilentMode) return;
    _ensureInit();
    if (_pool.isEmpty) return;
    try {
      final player = _pool[_poolIdx % _pool.length];
      _poolIdx++;
      await player.stop();
      await player.play(AssetSource('audio/$fileName'), volume: volume);
    } catch (_) {
      // Safe fallback in headless test environments
    }
  }

  void playUnscrew() {
    _play('unscrew.wav', volume: 0.75);
    if (hapticsEnabled) HapticFeedback.lightImpact();
  }

  void playPop() {
    _play('pop.wav', volume: 0.7);
  }

  void playBoxComplete() {
    _play('box_complete.wav', volume: 0.85);
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  void playGlassDrop() {
    _play('glass_drop.wav', volume: 0.6);
  }

  void playGlassShatter() {
    _play('glass_shatter.wav', volume: 0.9);
    if (hapticsEnabled) HapticFeedback.heavyImpact();
  }

  void playBlocked() {
    _play('blocked.wav', volume: 0.6);
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }

  void playDrill() {
    if (soundEnabled && !testSilentMode) {
      _ensureInit();
      final dp = _drillPlayer;
      if (dp != null) {
        dp
            .stop()
            .then((_) => dp.play(AssetSource('audio/drill.wav'), volume: 0.88))
            .catchError((_) {});
      } else {
        _play('drill.wav', volume: 0.88);
      }
    }
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  /// Stops any in-progress drill sound (e.g. on Pause or exiting GameScreen).
  void stopDrill() {
    if (testSilentMode) return;
    final dp = _drillPlayer;
    if (dp != null) {
      dp.stop().catchError((_) {});
    }
  }

  void playBroom() {
    if (soundEnabled && !testSilentMode) {
      _ensureInit();
      final bp = _broomPlayer;
      if (bp != null) {
        bp
            .stop()
            .then((_) => bp.play(AssetSource('audio/broom.wav'), volume: 0.85))
            .catchError((_) {});
      } else {
        _play('broom.wav', volume: 0.85);
      }
    }
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  /// Stops any in-progress broom sweep sound (e.g. on Pause or exiting GameScreen).
  void stopBroom() {
    if (testSilentMode) return;
    final bp = _broomPlayer;
    if (bp != null) {
      bp.stop().catchError((_) {});
    }
  }

  void playLevelWin() {
    _play('level_win.wav', volume: 0.9);
    if (hapticsEnabled) HapticFeedback.heavyImpact();
  }

  void playButtonTap() {
    _play('button_tap.wav', volume: 0.55);
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }
}
