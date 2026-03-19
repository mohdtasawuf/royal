import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

import 'board_visuals.dart';
import 'package:flutter_app/game_view.dart';
import 'package:flutter_app/services/theme_controller.dart';

class BoardComponent extends PositionComponent with TapCallbacks {
  static const double tileSize = 50.0; // Scalable?

  BoardComponent() {
    size = Vector2(tileSize * 8, tileSize * 8);
    
    // Listen to theme changes and trigger repaint
    ThemeController().addListener(_onThemeChanged);
  }
  
  void _onThemeChanged() {
    // Force a repaint when theme changes
  }

  @override
  void render(Canvas canvas) {
    final painter = BoardPainter(theme: ThemeController().currentTheme);
    painter.paint(canvas, size.toSize());
  }
  
  @override
  void onRemove() {
    ThemeController().removeListener(_onThemeChanged);
    super.onRemove();
  }

  Vector2 getTileCenter(int x, int y) {
    return Vector2(
      x * tileSize + tileSize / 2,
      y * tileSize + tileSize / 2, // Reverting standard rendering (0 is top)
    );
  }

  @override
  void onTapUp(TapUpEvent event) {
    final grid = pointToGrid(event.localPosition);
    if (grid.x != -1) {
       final game = findGame() as BoardFlameGame;
       game.onBoardTap(Vector2(grid.x.toDouble(), grid.y.toDouble()));
    }
  }

  // Returns -1 if out of bounds
  ({int x, int y}) pointToGrid(Vector2 point) {
    int x = (point.x / tileSize).floor();
    int y = (point.y / tileSize).floor();
    
    if (x < 0 || x >= 8 || y < 0 || y >= 8) return (x: -1, y: -1);
    return (x: x, y: y);
  }
}
