
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:game_core/game_core.dart';

class GameStorage {
  static const String _keyGameState = 'saved_game_state';

  Future<void> saveGame(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(state.toJson());
    await prefs.setString(_keyGameState, jsonString);
  }

  Future<GameState?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyGameState);
    if (jsonString == null) return null;

    try {
      final jsonMap = jsonDecode(jsonString);
      return GameState.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyGameState);
  }
  
  Future<bool> hasSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyGameState);
  }
}
