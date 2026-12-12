import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Plays tactile ASMR sound effects and haptic feedback for OnScrewNuts.
///
/// Pre-caches all audio assets at startup (`SoundService.instance.init()`) so
/// every SFX and the 6-second victory fanfare fire with minimal latency and
/// zero Android/Windows MediaPlayer state-machine errors.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  /// Complete list of audio assets under `assets/audio/`.
  static const List<String> allAudioFiles = [
    'blocked.wav',
    'box_complete.wav',
    'broom.wav',
    'button_tap.wav',
    'drill.wav',
    'glass_drop.wav',
    'glass_shatter.wav',
    'level_win.mp3',
    'pop.wav',
    'screw_drop.wav',
    'unscrew.wav',
  ];

  bool soundEnabled = true;
  bool hapticsEnabled = true;
  bool testSilentMode = false;

  /// Incremented every time [playLevelWin] triggers (with [soundEnabled] == true),
  /// allowing automated tests to verify winning sound fires on every level completion.
  int winPlayCount = 0;

  /// Incremented every time [playBroom] triggers (with [soundEnabled] == true).
  int broomPlayCount = 0;

  final List<AudioPlayer> _pool = [];
  final Map<String, Source> _cachedSources = {};
  AudioPlayer? _drillPlayer;
  AudioPlayer? _broomPlayer;
  AudioPlayer? _winPlayer;
  int _poolIdx = 0;
  Future<void>? _initFuture;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Pre-configures multi-sound game audio context, pre-caches all 11 audio assets
  /// to local files (eliminating first-tap copy races), and initializes audio players.
  Future<void> init() {
    if (_initialized || testSilentMode) return Future<void>.value();
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    try {
      // 1. Configure multi-sound mixing on mobile so screw/star/box SFX never
      // steal Android/iOS audio focus from the 6-second victory fanfare.
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        try {
          await AudioPlayer.global.setAudioContext(
            AudioContext(
              android: const AudioContextAndroid(
                stayAwake: false,
                contentType: AndroidContentType.sonification,
                usageType: AndroidUsageType.game,
                audioFocus: AndroidAudioFocus.none,
              ),
              iOS: AudioContextIOS(
                category: AVAudioSessionCategory.ambient,
                options: const {AVAudioSessionOptions.mixWithOthers},
              ),
            ),
          );
        } catch (e) {
          debugPrint('[SOUND] AudioContext config warning: $e');
        }
      }

      // 2. Pre-cache every audio file once so rapid taps never collide on temp disk writes.
      for (final fileName in allAudioFiles) {
        final assetKey = 'audio/$fileName';
        try {
          if (kIsWeb) {
            _cachedSources[fileName] = AssetSource(assetKey);
          } else {
            final cachedFile = await AudioCache.instance.loadAsFile(assetKey);
            _cachedSources[fileName] = DeviceFileSource(cachedFile.path);
          }
        } catch (e) {
          debugPrint('[SOUND] Preload fallback for $fileName: $e');
          _cachedSources[fileName] = AssetSource(assetKey);
        }
      }

      // 3. Create & properly await-configure the 6-player SFX pool and 3 dedicated players.
      if (_pool.isEmpty) {
        for (int i = 0; i < 6; i++) {
          final player = AudioPlayer();
          await player.setPlayerMode(PlayerMode.mediaPlayer);
          await player.setReleaseMode(ReleaseMode.stop);
          _pool.add(player);
        }
      }

      _drillPlayer ??= AudioPlayer();
      await _drillPlayer!.setPlayerMode(PlayerMode.mediaPlayer);
      await _drillPlayer!.setReleaseMode(ReleaseMode.stop);

      _broomPlayer ??= AudioPlayer();
      await _broomPlayer!.setPlayerMode(PlayerMode.mediaPlayer);
      await _broomPlayer!.setReleaseMode(ReleaseMode.stop);

      _winPlayer ??= AudioPlayer();
      await _winPlayer!.setPlayerMode(PlayerMode.mediaPlayer);
      await _winPlayer!.setReleaseMode(ReleaseMode.stop);

      _initialized = true;
      debugPrint(
        '[SOUND] Ready: ${_cachedSources.length}/${allAudioFiles.length} assets cached '
        '(soundEnabled=$soundEnabled)',
      );
    } catch (e) {
      debugPrint('[SOUND] Init failed: $e');
      _initFuture = null;
    }
  }

  Source _sourceFor(String fileName) {
    return _cachedSources[fileName] ?? AssetSource('audio/$fileName');
  }

  /// Safely stops [player] ONLY if it is currently playing or paused, preventing
  /// Android MediaPlayer / Windows MediaFoundation IllegalStateExceptions.
  Future<void> _safeStop(AudioPlayer player) async {
    final st = player.state;
    if (st == PlayerState.playing || st == PlayerState.paused) {
      try {
        await player.stop();
      } catch (e) {
        debugPrint('[SOUND] Stop warning: $e');
      }
    }
  }

  Future<void> _play(String fileName, {double volume = 0.85}) async {
    if (!soundEnabled || testSilentMode) return;
    await init();
    if (_pool.isEmpty) return;

    final player = _pool[_poolIdx % _pool.length];
    _poolIdx++;
    final source = _sourceFor(fileName);

    try {
      await _safeStop(player);
      await player.play(source, volume: volume);
    } catch (e) {
      debugPrint('[SOUND] Pool play error ($fileName): $e — retrying on fresh player');
      try {
        final fallback = AudioPlayer();
        await fallback.setReleaseMode(ReleaseMode.release);
        await fallback.play(AssetSource('audio/$fileName'), volume: volume);
      } catch (e2) {
        debugPrint('[SOUND] Fallback play failed ($fileName): $e2');
      }
    }
  }

  Future<void> _playDedicated(
    AudioPlayer? Function() getPlayer,
    String fileName, {
    required double volume,
  }) async {
    if (!soundEnabled || testSilentMode) return;
    await init();
    final player = getPlayer();
    if (player == null) {
      await _play(fileName, volume: volume);
      return;
    }
    try {
      await _safeStop(player);
      await player.play(_sourceFor(fileName), volume: volume);
    } catch (e) {
      debugPrint('[SOUND] Dedicated play error ($fileName): $e');
      await _play(fileName, volume: volume);
    }
  }

  void playUnscrew() {
    _play('unscrew.wav', volume: 0.90);
    if (hapticsEnabled) HapticFeedback.lightImpact();
  }

  void playScrewDrop() {
    _play('screw_drop.wav', volume: 0.88);
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }

  void playPop() {
    _play('pop.wav', volume: 0.78);
  }

  void playBoxComplete() {
    _play('box_complete.wav', volume: 0.90);
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  void playGlassDrop() {
    _play('glass_drop.wav', volume: 0.72);
  }

  void playGlassShatter() {
    _play('glass_shatter.wav', volume: 0.95);
    if (hapticsEnabled) HapticFeedback.heavyImpact();
  }

  void playBlocked() {
    _play('blocked.wav', volume: 0.72);
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }

  void playDrill() {
    _playDedicated(() => _drillPlayer, 'drill.wav', volume: 0.92);
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  /// Stops any in-progress drill sound (e.g. on Pause, Win, or exiting GameScreen).
  void stopDrill() {
    if (testSilentMode) return;
    final dp = _drillPlayer;
    if (dp != null) {
      _safeStop(dp);
    }
  }

  void playBroom() {
    if (soundEnabled) {
      broomPlayCount++;
      if (!testSilentMode) {
        _playDedicated(() => _broomPlayer, 'broom.wav', volume: 0.95);
      }
    }
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  /// Stops any in-progress broom sweep sound (e.g. on Pause, Win, or exiting GameScreen).
  void stopBroom() {
    if (testSilentMode) return;
    final bp = _broomPlayer;
    if (bp != null) {
      _safeStop(bp);
    }
  }

  /// Plays the celebratory brass victory fanfare on every level completion.
  void playLevelWin() {
    stopDrill();
    stopBroom();
    if (soundEnabled) {
      winPlayCount++;
      if (!testSilentMode) {
        _playDedicated(() => _winPlayer, 'level_win.mp3', volume: 1.0);
      }
    }
    if (hapticsEnabled) HapticFeedback.heavyImpact();
  }

  /// Stops any in-progress victory fanfare (e.g. on Next Level, Restart, Pause, or exit).
  void stopLevelWin() {
    if (testSilentMode) return;
    final wp = _winPlayer;
    if (wp != null) {
      _safeStop(wp);
    }
  }

  void playButtonTap() {
    _play('button_tap.wav', volume: 0.85);
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }
}
