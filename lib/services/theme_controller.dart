
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PieceStyle {
  standard,
  wooden,
  modern,
  glass,
  royal,
  neon,
  icy,
}

class GameTheme {
  final String name;
  final Color boardLight;
  final Color boardDark;
  final PieceStyle pieceStyle;
  final Color background;
  final Color accent;

  const GameTheme({
    required this.name,
    required this.boardLight,
    required this.boardDark,
    required this.pieceStyle,
    required this.background,
    required this.accent,
  });

  static const standard = GameTheme(
    name: 'Classic',
    boardLight: Color(0xFFEEEED2),
    boardDark: Color(0xFF769656),
    pieceStyle: PieceStyle.standard,
    background: Color(0xFF302E2B),
    accent: Colors.amber,
  );

  static const royal = GameTheme(
    name: 'Royal',
    boardLight: Color(0xFFE8C39E),
    boardDark: Color(0xFF8B4513),
    pieceStyle: PieceStyle.royal,
    background: Color(0xFF2C1E14),
    accent: Color(0xFFFFD700),
  );
  
  static const neon = GameTheme(
    name: 'Neon',
    boardLight: Color(0xFF1F1F1F),
    boardDark: Color(0xFF333333),
    pieceStyle: PieceStyle.neon,
    background: Colors.black,
    accent: Colors.cyanAccent,
  );

  static const icy = GameTheme(
    name: 'Frozen',
    boardLight: Color(0xFFE0F7FA),
    boardDark: Color(0xFF81D4FA),
    pieceStyle: PieceStyle.icy,
    background: Color(0xFF102027),
    accent: Colors.lightBlueAccent,
  );
}

class ThemeController extends ChangeNotifier {
  static final ThemeController _instance = ThemeController._internal();
  factory ThemeController() => _instance;
  ThemeController._internal() {
    _loadTheme();
  }

  GameTheme _currentTheme = GameTheme.standard;
  GameTheme get currentTheme => _currentTheme;

  PieceStyle _currentPieceStyle = PieceStyle.standard;
  PieceStyle get currentPieceStyle => _currentPieceStyle;

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('theme_name') ?? 'Classic';
    final pieceStyleName = prefs.getString('piece_style') ?? 'standard';
    switch (themeName) {
      case 'Royal': _currentTheme = GameTheme.royal; break;
      case 'Neon': _currentTheme = GameTheme.neon; break;
      case 'Frozen': _currentTheme = GameTheme.icy; break;
      default: _currentTheme = GameTheme.standard;
    }
    _currentPieceStyle = PieceStyle.values.firstWhere(
      (style) => style.name == pieceStyleName,
      orElse: () => _currentTheme.pieceStyle,
    );
    notifyListeners();
  }
  
  void setTheme(GameTheme theme) async {
    _currentTheme = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_name', theme.name);
  }

  void setPieceStyle(PieceStyle style) async {
    _currentPieceStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('piece_style', style.name);
  }

  ThemeData getThemeData() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _currentTheme.accent,
      scaffoldBackgroundColor: _currentTheme.background,
      colorScheme: ColorScheme.dark(
        primary: _currentTheme.accent,
        secondary: _currentTheme.accent,
        surface: _currentTheme.background,
      ),
      useMaterial3: true,
    );
  }
}

