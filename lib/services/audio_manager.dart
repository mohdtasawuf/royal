import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'app_state_manager.dart';

class AudioManager {
  // True singleton
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;

  @visibleForTesting
  static void setMock(AudioManager mock) {
    // Note: Can't easily overwrite a final _instance, but typically for testing we might need dependency injection.
    // For this project, we'll keep the final instance approach for stability.
  }

  AudioManager._internal() {
    _player = AudioPlayer();
  }

  @visibleForTesting
  AudioManager.test(); // Fields remain uninitialized, subclass must override methods

  late final AudioPlayer _player;

  bool _isMusicMuted = false;
  bool _isSfxMuted = false;

  bool get isMusicMuted => _isMusicMuted;
  bool get isSfxMuted => _isSfxMuted;

  AppState _lastMusicType = AppState.menu;

  Future<void> init() async {}

  void toggleMusic() {
    _isMusicMuted = !_isMusicMuted;
    if (_isMusicMuted) {
      _player.pause();
    } else {
      _player.resume();
    }
  }

  void pauseMusic() {
    if (!_isMusicMuted) {
      _player.pause();
      debugPrint('MUSIC_PAUSED');
    }
  }

  void resumeMusic() {
    if (!_isMusicMuted) {
      _player.resume();
      debugPrint('MUSIC_RESUMED');
    }
  }

  void toggleSfx() {
    _isSfxMuted = !_isSfxMuted;
    debugPrint('SFX_TOGGLED: $_isSfxMuted');
  }

  Future<void> playMenuMusic() async {
    if (_isMusicMuted) return;
    const assetPath = 'audio/gamemenu_background.mp3';
    debugPrint('PLAYING ASSET: $assetPath');
    // Force restart — do not deduplicate on menu return
    try {
      _lastMusicType = AppState.menu;
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(assetPath));
      await _player.setVolume(0.5);
      debugPrint('MENU MUSIC STARTED');
    } catch (e) {
      debugPrint("Error playing menu music: $e");
    }
  }

  Future<void> stopMusic() async {
    await _player.stop();
    debugPrint('GAME_MUSIC_STOPPED');
  }

  Future<void> playGameplayMusic() async {
    if (_isMusicMuted) return;
    const assetPath = 'audio/during_gameplaymusic.mp3';
    debugPrint('PLAYING ASSET: $assetPath');
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(assetPath));
      debugPrint('GAME_MUSIC_STARTED');
    } catch (e) {
      debugPrint("Error playing gameplay music: $e");
    }
  }

  Future<void> playVictory() async {
    if (_isSfxMuted) return;
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.release);
      await _player.play(AssetSource('audio/victory.mp3'));
      debugPrint('RESULT_MUSIC_STARTED');
    } catch (e) {
      debugPrint("Error playing victory audio: $e");
    }
  }

  Future<void> playDefeat() async {
    if (_isSfxMuted) return;
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.release);
      await _player.play(AssetSource('audio/defeat.mp3'));
      debugPrint('RESULT_MUSIC_STARTED');
    } catch (e) {
      debugPrint("Error playing defeat audio: $e");
    }
  }

  Future<void> stopResultAudio() async {
    await _player.stop();
    debugPrint('RESULT_MUSIC_STOPPED');
  }

  Future<void> playMoveSfx() async {
    if (_isSfxMuted) return;
    try {
      final sfxPlayer = AudioPlayer();
      await sfxPlayer.play(AssetSource('sounds/move.mp3'));
      sfxPlayer.onPlayerComplete.listen((_) => sfxPlayer.dispose());
      debugPrint('MOVE SFX TRIGGERED');
    } catch (e) {
      debugPrint("Error playing move sfx: $e");
    }
  }

  Future<void> _playSfx(String path) async {
    if (_isSfxMuted) return;
    try {
      // Create a NEW player instance for every SFX to ensure it never overlaps/cuts music
      final player = AudioPlayer();
      await player.setVolume(1.0); // SFX louder than music
      await player.play(AssetSource(path));
      player.onPlayerComplete.listen((event) {
        player.dispose();
      });
      debugPrint('SFX_PLAYED: $path');
    } catch (e) {
      debugPrint("Error playing sfx: $e");
    }
  }

  void playCapture() => _playSfx('sounds/capture.mp3');

  void playPowerUp() => _playSfx('sounds/king_power_up.mp3');

  void playPowerDown() => _playSfx('sounds/king_power_down.mp3');

  void playPowerBreak() => _playSfx('sounds/king_power_break.mp3');

  void playIllegal() => _playSfx('sounds/capture.mp3');
}
