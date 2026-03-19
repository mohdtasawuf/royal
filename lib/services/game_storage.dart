
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:game_core/game_core.dart';

class GameStorage {
  static const _keyGameState = 'saved_game_state';
  static const _keySessionAiEnabled = 'saved_session_ai_enabled';
  static const _keySessionAiDifficulty = 'saved_session_ai_difficulty';
  static const _keySessionIsCareer = 'saved_session_is_career';
  static const _keySessionCareerLevel = 'saved_session_career_level';
  static const _keySessionCurrentPoints = 'saved_session_current_points';

  static final GameStorage instance = GameStorage._internal();
  GameStorage._internal();
  factory GameStorage() => instance;

  Future<void> saveGame(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(state.toJson());
    await prefs.setString(_keyGameState, jsonStr);
    debugPrint('SAVE WRITTEN len=${jsonStr.length}');
  }

  Future<GameState?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final jsonStr = prefs.getString(_keyGameState);
      if (jsonStr == null) {
        debugPrint('NO SAVE FOUND');
        return null;
      } else {
        debugPrint('SAVE LOADED');
        return GameState.fromJson(jsonDecode(jsonStr));
      }
    } catch (e) {
      await prefs.remove(_keyGameState);
      debugPrint('SAVE LOAD ERROR: $e');
      return null;
    }
  }

  Future<void> clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyGameState);
    await prefs.remove(_keySessionAiEnabled);
    await prefs.remove(_keySessionAiDifficulty);
    await prefs.remove(_keySessionIsCareer);
    await prefs.remove(_keySessionCareerLevel);
    await prefs.remove(_keySessionCurrentPoints);
  }

  Future<bool> hasSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyGameState);
  }

  Future<void> saveSessionContext({
    required bool aiEnabled,
    required AIDifficulty? aiDifficulty,
    required bool isCareerMode,
    required int careerLevel,
    required int currentPoints,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySessionAiEnabled, aiEnabled);
    if (aiDifficulty != null) {
      await prefs.setString(_keySessionAiDifficulty, aiDifficulty.name);
    } else {
      await prefs.remove(_keySessionAiDifficulty);
    }
    await prefs.setBool(_keySessionIsCareer, isCareerMode);
    await prefs.setInt(_keySessionCareerLevel, careerLevel);
    await prefs.setInt(_keySessionCurrentPoints, currentPoints);
  }

  Future<({
    bool aiEnabled,
    AIDifficulty? aiDifficulty,
    bool isCareerMode,
    int careerLevel,
    int currentPoints
  })> loadSessionContext() async {
    final prefs = await SharedPreferences.getInstance();
    final aiEnabled = prefs.getBool(_keySessionAiEnabled) ?? false;
    final difficultyName = prefs.getString(_keySessionAiDifficulty);
    final isCareerMode = prefs.getBool(_keySessionIsCareer) ?? false;
    final careerLevel = prefs.getInt(_keySessionCareerLevel) ?? 1;
    final currentPoints = prefs.getInt(_keySessionCurrentPoints) ?? 0;

    AIDifficulty? aiDifficulty;
    if (difficultyName != null) {
      try {
        aiDifficulty = AIDifficulty.values.firstWhere((d) => d.name == difficultyName);
      } catch (_) {
        aiDifficulty = null;
      }
    }

    return (
      aiEnabled: aiEnabled,
      aiDifficulty: aiDifficulty,
      isCareerMode: isCareerMode,
      careerLevel: careerLevel,
      currentPoints: currentPoints,
    );
  }

  // ─── Career Progress ──────────────────────────────────────────────────────
  static const _keyCareerLevel = 'career_level';
  static const _keyCareerPoints = 'career_points';
  static const _keyCareerWins = 'career_wins';
  static const _keyCareerLosses = 'career_losses';
  static const _keyCareerGoldMedals = 'career_gold_medals';
  static const _keyCareerSilverMedals = 'career_silver_medals';
  static const _keyCareerLevelMedals = 'career_level_medals'; // JSON map<level, medalType>

  Future<Map<String, dynamic>> getCareerProgress() async {
    final prefs = await SharedPreferences.getInstance();
    Map<int, String> levelMedals = {};
    final rawMedals = prefs.getString(_keyCareerLevelMedals);
    if (rawMedals != null) {
      try {
        final decoded = jsonDecode(rawMedals) as Map<String, dynamic>;
        levelMedals = decoded.map((k, v) => MapEntry(int.parse(k), v as String));
      } catch (_) {}
    }
    return {
      'level': prefs.getInt(_keyCareerLevel) ?? 1,
      'points': prefs.getInt(_keyCareerPoints) ?? 0,
      'wins': prefs.getInt(_keyCareerWins) ?? 0,
      'losses': prefs.getInt(_keyCareerLosses) ?? 0,
      'goldMedals': prefs.getInt(_keyCareerGoldMedals) ?? 0,
      'silverMedals': prefs.getInt(_keyCareerSilverMedals) ?? 0,
      'levelMedals': levelMedals,
    };
  }

  /// Called after a career game ends.
  /// [isWin] — did the player win?
  /// [isStalemate] — was it anti-stalemate (highest impact)?
  /// [level] — the career level played
  /// [pointsDelta] — net points change to apply
  Future<void> recordCareerResult({
    required bool isWin,
    required bool isStalemate,
    required int level,
    required int pointsDelta,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final currentLevel = prefs.getInt(_keyCareerLevel) ?? 1;
    final currentPoints = prefs.getInt(_keyCareerPoints) ?? 0;
    final wins = prefs.getInt(_keyCareerWins) ?? 0;
    final losses = prefs.getInt(_keyCareerLosses) ?? 0;
    final gold = prefs.getInt(_keyCareerGoldMedals) ?? 0;
    final silver = prefs.getInt(_keyCareerSilverMedals) ?? 0;

    Map<int, String> levelMedals = {};
    final rawMedals = prefs.getString(_keyCareerLevelMedals);
    if (rawMedals != null) {
      try {
        final decoded = jsonDecode(rawMedals) as Map<String, dynamic>;
        levelMedals = decoded.map((k, v) => MapEntry(int.parse(k), v as String));
      } catch (_) {}
    }

    // Update points
    final newPoints = (currentPoints + pointsDelta).clamp(0, 999999);

    if (isWin) {
      await prefs.setInt(_keyCareerWins, wins + 1);

      // Advance level (max 10)
      final newLevel = (level + 1).clamp(1, 11); // 11 = completed all
      if (newLevel > currentLevel) {
        await prefs.setInt(_keyCareerLevel, newLevel);
      }

      // Medal assignment — brief hierarchy: anti-stalemate > material annihilation
      final medal = isStalemate ? 'gold' : 'silver';
      if (isStalemate) {
        await prefs.setInt(_keyCareerGoldMedals, gold + 1);
      } else {
        await prefs.setInt(_keyCareerSilverMedals, silver + 1);
      }

      // Track best medal per level (gold beats silver)
      final existing = levelMedals[level];
      if (existing == null || (existing == 'silver' && medal == 'gold')) {
        levelMedals[level] = medal;
        await prefs.setString(
          _keyCareerLevelMedals,
          jsonEncode(levelMedals.map((k, v) => MapEntry(k.toString(), v))),
        );
      }
    } else {
      await prefs.setInt(_keyCareerLosses, losses + 1);
    }

    await prefs.setInt(_keyCareerPoints, newPoints);
  }

  // Career session logic removed from GameStorage as requested to enforce atomic saved_game_state
}
