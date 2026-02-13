import 'package:flutter/material.dart';
import 'package:flutter_app/components/board_visuals.dart';

enum AppearanceMode { light, dark, auto }

class ThemeController extends ChangeNotifier {
  static final ThemeController _instance = ThemeController._internal();
  factory ThemeController() => _instance;
  ThemeController._internal();

  BoardTheme _boardTheme = BoardTheme.standard;
  AppearanceMode _appearanceMode = AppearanceMode.dark;

  BoardTheme get boardTheme => _boardTheme;
  AppearanceMode get appearanceMode => _appearanceMode;
  
  bool get isDarkMode => _appearanceMode == AppearanceMode.dark;

  void setBoardTheme(BoardTheme theme) {
    _boardTheme = theme;
    notifyListeners();
  }

  void setAppearanceMode(AppearanceMode mode) {
    _appearanceMode = mode;
    notifyListeners();
  }
  
  ThemeData getThemeData() {
    if (_appearanceMode == AppearanceMode.light) {
      return ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.grey[200],
        colorScheme: const ColorScheme.light(
          primary: Colors.amber,
          secondary: Colors.amberAccent,
        ),
      );
    }
    
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF1a1a1a),
      colorScheme: const ColorScheme.dark(
        primary: Colors.amber,
        secondary: Colors.amberAccent,
      ),
    );
  }
}
