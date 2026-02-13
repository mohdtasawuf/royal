
import 'package:flutter/material.dart';

enum BoardTheme { standard, wood, marble }

class BoardPainter extends CustomPainter {
  final BoardTheme theme;
  
  BoardPainter({this.theme = BoardTheme.standard});

  @override
  void paint(Canvas canvas, Size size) {
    final tileSize = size.width / 8;
    
    Color lightColor;
    Color darkColor;
    
    switch (theme) {
      case BoardTheme.wood:
        lightColor = const Color(0xFFF0D9B5);
        darkColor = const Color(0xFFB58863);
        break;
      case BoardTheme.marble:
        lightColor = const Color(0xFFE0E0E0);
        darkColor = const Color(0xFF616161);
        break;
      case BoardTheme.standard:
      default:
        lightColor = const Color.fromARGB(255, 240, 217, 181);
        darkColor = const Color.fromARGB(255, 181, 136, 99);
        break;
    }

    final paint = Paint();

    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final isLight = (x + y) % 2 == 0;
        paint.color = isLight ? lightColor : darkColor;
        
        // Elevation effect (Gradient) for premium look
        final rect = Rect.fromLTWH(x * tileSize, y * tileSize, tileSize, tileSize);
        canvas.drawRect(rect, paint);
        
        // Inner shadow/Highlight for depth
        // This is a subtle effect
        if (theme == BoardTheme.standard) {
          // Add border for high contrast?
        }
      }
    }
    
    // Vignette effect for depth (subtle dark gradient at edges)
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
    
    // Enhanced board border with shadow
    final borderShadow = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 3);
    canvas.drawRect(Rect.fromLTWH(-2, -2, size.width + 4, size.height + 4), borderShadow);
    
    final borderPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.brown[800]!, Colors.brown[900]!, Colors.brown[800]!],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);
    
    // Coordinates (optional, can stay simple)
    // ...
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
