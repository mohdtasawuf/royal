import 'package:flutter/foundation.dart';
import 'dart:async';
import 'audio_manager.dart';

enum AppState { menu, gameplay, paused, result }

class AppStateManager extends ChangeNotifier {
  static final AppStateManager _instance = AppStateManager._internal();
  factory AppStateManager() => _instance;

  AppStateManager._internal();

  AppState _currentState = AppState.menu;
  AppState _previousState = AppState.menu;
  Timer? _resultTimer;

  AppState get currentState => _currentState;

  /// Changes the state and automatically triggers mapped audio logic.
  void changeState(AppState newState, {bool isVictory = false}) {
    if (_currentState == newState && newState != AppState.result) return;
    
    debugPrint('[AppStateManager] Transitioning from $_currentState to $newState');
    
    // Track previous state for un-pausing
    if (newState == AppState.paused) {
      if (_currentState != AppState.paused) {
         _previousState = _currentState;
      }
    }

    // Cancel any pending result timer if we manually change state
    _resultTimer?.cancel();

    _currentState = newState;

    // Handle audio mapping
    switch (newState) {
      case AppState.menu:
        AudioManager().playMenuMusic();
        break;
      case AppState.gameplay:
        AudioManager().playGameplayMusic();
        break;
      case AppState.paused:
        AudioManager().pauseMusic();
        break;
      case AppState.result:
        if (isVictory) {
          AudioManager().playVictory();
        } else {
          AudioManager().playDefeat();
        }
        
        // Start auto-dismiss timer inside the state manager, NOT the UI
        _resultTimer = Timer(const Duration(seconds: 3), () {
            changeState(AppState.menu);
        });
        break;
    }
    
    notifyListeners();
  }

  void resumeFromPause() {
    if (_currentState == AppState.paused) {
      changeState(_previousState);
    }
  }
}
