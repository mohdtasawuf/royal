import 'package:flame/components.dart';
import 'package:flutter/material.dart';

enum IndicatorType { move, capture }

class MoveIndicatorComponent extends PositionComponent {
  final IndicatorType type;
  final double radius;

  MoveIndicatorComponent({
    required this.type,
    required Vector2 position,
    required double size,
  }) : radius = size / 2, super(position: position, size: Vector2.all(size)) {
    anchor = Anchor.center;
    priority = 5; // Below pieces (10), above board (0)
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);

    if (type == IndicatorType.move) {
      // Solid circle with opacity
      final paint = Paint()
        ..color = const Color(0xFFB58863).withOpacity(0.5) // Classic wood dark color or generic grey?
        // Chess.com style is usually a grey dot on empty squares
        ..color = Colors.black.withOpacity(0.15)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(center, radius * 0.35, paint);
    } else {
      // Ring for capture
      // Chess.com style: large ring around the piece being captured
      final paint = Paint()
        ..color = Colors.black.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6;
        
      canvas.drawCircle(center, radius * 0.9, paint);
    }
  }
}
