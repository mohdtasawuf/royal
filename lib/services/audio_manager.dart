
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioManager {
  static AudioManager? _instance;
  factory AudioManager() => _instance ??= AudioManager._internal();

  @visibleForTesting
  static void setMock(AudioManager mock) {
    _instance = mock;
  }

  AudioManager._internal() {
    _musicPlayer = AudioPlayer();
    _sfxPlayer = AudioPlayer();
  }
  
  @visibleForTesting
  AudioManager.test(); // Fields remain uninitialized, subclass must override methods

  late final AudioPlayer _musicPlayer;
  late final AudioPlayer _sfxPlayer;

  bool _isMusicMuted = false;
  bool _isSfxMuted = false;

  bool get isMusicMuted => _isMusicMuted;
  bool get isSfxMuted => _isSfxMuted;

  Future<void> init() async {
    // Preload sounds if necessary
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
  }

  void toggleMusic() {
    _isMusicMuted = !_isMusicMuted;
    if (_isMusicMuted) {
      _musicPlayer.pause();
    } else {
      _musicPlayer.resume();
    }
  }

  void toggleSfx() {
    _isSfxMuted = !_isSfxMuted;
  }

  Future<void> playMenuMusic() async {
    if (_isMusicMuted) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource('audio/gamemenu_background.mp3'));
      await _musicPlayer.setVolume(0.5); 
    } catch (e) {
      debugPrint("Error playing menu music: $e");
    }
  }

  Future<void> playGameMusic() async {
    if (_isMusicMuted) return;
    try {
      await _musicPlayer.stop();
      // User requested gamemenu_background.mp3 for game screen as well
      await _musicPlayer.play(AssetSource('audio/gamemenu_background.mp3'));
      await _musicPlayer.setVolume(0.3);
    } catch (e) {
      debugPrint("Error playing game music: $e");
    }
  }
  
  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  Future<void> _playSfx(String path) async {
    if (_isSfxMuted) return;
    try {
      // For SFX, we often want overlapping sounds, so we create a new player or use a pool
      // For simplicity in this singleton, we just fire and forget with a new player for each sfx 
      // or valid approach is to use a pool. 
      // AudioPlayer().play is a valid way for fire-and-forget SFX in newer versions if we don't mind garbage collection.
      
      final player = AudioPlayer();
      await player.play(AssetSource(path));
      player.onPlayerComplete.listen((event) {
        player.dispose();
      });
    } catch (e) {
       debugPrint("Error playing sfx: $e");
    }
  }

  void playMove() => _playSfx('sounds/move.mp3');
  void playCapture() => _playSfx('sounds/capture.mp3');
  void playWin() => _playSfx('sounds/game_win.mp3');
  void playLoss() => _playSfx('sounds/game_lose.mp3');
  void playIllegal() => _playSfx('sounds/illegal.mp3');
  // For now we might not have these specific files, the user prompt said:
  // "Improved gameplay sound effects and feedback. External assets may be downloaded/generated"
  // I will assume for now I need to hook them up, and if files are missing I should create dummy or use what's there.
  // The user only listed 2 audio files: gamemenu_background.mp3, during_gameplaymusic.mp3.
  // I'll stick to those for music. For SFX, I'll need to generate or add them.
  // I'll mock the paths for now.
}
