
import 'package:flutter/material.dart';
import 'package:flutter_app/services/theme_controller.dart';

class BoardPainter extends CustomPainter {
  final GameTheme theme;
  
  BoardPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final tileSize = size.width / 8;
    
    // Theme Colors
    final lightColor = theme.boardLight;
    final darkColor = theme.boardDark;

    final paint = Paint();

    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final isLight = (x + y) % 2 == 0;
        paint.color = isLight ? lightColor : darkColor;
        
        // Rect
        final rect = Rect.fromLTWH(x * tileSize, y * tileSize, tileSize, tileSize);
        canvas.drawRect(rect, paint);
      }
    }
    
    // Vignette effect for depth
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.8,
        colors: [
          Colors.transparent,
          Colors.black.withOpacity(0.15),
        ],
        stops: const [0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignettePaint);
    
    // Border
    final borderPaint = Paint()
      ..color = theme.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) {
    return oldDelegate.theme.name != theme.name;
  }
}
