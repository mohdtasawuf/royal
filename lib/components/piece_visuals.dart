
import 'package:flutter/material.dart';
import 'package:game_core/game_core.dart';

class PiecePainter extends CustomPainter {
  final Piece piece;
  final double size;

  PiecePainter({required this.piece, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Colors
    final isWhite = piece.owner == 'white';
    final primary = isWhite ? const Color(0xFFEEEED2) : const Color(0xFF333333);
    final secondary = isWhite ? const Color(0xFF333333) : const Color(0xFFEEEED2);
    final shadow = Colors.black.withAlpha(100);

    // Scale context
    final scale = size / 100.0;
    canvas.save();
    canvas.scale(scale, scale);

    // Enhanced shadow with gradient effect
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.black.withOpacity(0.3), Colors.transparent],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromLTWH(15, 80, 70, 15))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    
    canvas.drawOval(Rect.fromLTWH(15, 80, 70, 15), shadowPaint);

    // Create gradient paint for piece body
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isWhite
            ? [const Color(0xFFFFFFF0), const Color(0xFFD4D4C8)]
            : [const Color(0xFF4A4A4A), const Color(0xFF1A1A1A)],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100))
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(isWhite ? 0.4 : 0.2),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(0, 0, 50, 50))
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = secondary
      ..strokeWidth = 2.5
      ..isAntiAlias = true;

    final path = Path();

    switch (piece.type) {
      case 'pawn':
        _drawPawn(path);
        break;
      case 'rook':
        _drawRook(path);
        break;
      case 'knight':
        _drawKnight(path);
        break;
      case 'bishop':
        _drawBishop(path);
        break;
      case 'queen':
        _drawQueen(path);
        break;
      case 'king':
        _drawKing(path);
        break;
    }

    // Draw piece with gradient
    canvas.drawPath(path, gradientPaint);
    
    // Add highlight for depth
    final highlightPath = Path();
    _drawHighlight(highlightPath, piece.type);
    canvas.drawPath(highlightPath, highlightPaint);
    
    // Stroke outline
    canvas.drawPath(path, strokePaint);

    // Add details (eyes, cross, etc)
    _drawDetails(canvas, secondary);

    canvas.restore();
  }

  void _drawPawn(Path path) {
    // Simple pawn shape
    path.moveTo(50, 15);
    path.addOval(Rect.fromCircle(center: const Offset(50, 25), radius: 12));
    path.moveTo(35, 40);
    path.quadraticBezierTo(50, 35, 65, 40);
    path.lineTo(60, 75);
    path.lineTo(70, 85);
    path.lineTo(30, 85);
    path.lineTo(40, 75);
    path.lineTo(35, 40);
  }

  void _drawRook(Path path) {
    // Castle turret
    path.moveTo(25, 85);
    path.lineTo(75, 85); // Base
    path.lineTo(70, 75);
    path.lineTo(70, 30);
    path.lineTo(75, 25);
    // Battlements
    path.lineTo(75, 15);
    path.lineTo(65, 15);
    path.lineTo(65, 20);
    path.lineTo(55, 20);
    path.lineTo(55, 15);
    path.lineTo(45, 15);
    path.lineTo(45, 20);
    path.lineTo(35, 20);
    path.lineTo(35, 15);
    path.lineTo(25, 15);
    path.lineTo(25, 25);
    path.lineTo(30, 30);
    path.lineTo(30, 75);
    path.lineTo(25, 85);
  }

  void _drawKnight(Path path) {
    // Horse head profile
    path.moveTo(30, 85);
    path.lineTo(70, 85); // Base
    path.lineTo(65, 75);
    path.quadraticBezierTo(70, 60, 70, 45); // Neck back
    path.quadraticBezierTo(70, 20, 55, 15); // Head top
    path.lineTo(45, 15); // Ear/Mane start
    path.quadraticBezierTo(40, 25, 30, 35); // Snout top
    path.lineTo(30, 45); // Snout front
    path.lineTo(40, 50); // Jaw
    path.quadraticBezierTo(35, 65, 35, 75); // Neck front
    path.lineTo(30, 85);
  }

  void _drawBishop(Path path) {
    // Miter
    path.moveTo(50, 10);
    path.addOval(Rect.fromCircle(center: const Offset(50, 8), radius: 3)); // Top knob
    
    path.moveTo(50, 12);
    // Miter shape
    path.quadraticBezierTo(70, 30, 60, 60);
    path.lineTo(65, 75);
    path.lineTo(70, 85);
    path.lineTo(30, 85);
    path.lineTo(35, 75);
    path.lineTo(40, 60);
    path.quadraticBezierTo(30, 30, 50, 12);
  }

  void _drawQueen(Path path) {
    // Crown
     path.moveTo(30, 85);
     path.lineTo(70, 85);
     path.lineTo(65, 75); // Base collar
     path.lineTo(60, 40); // Body
     // Crown points
     path.lineTo(75, 20);
     path.lineTo(60, 25);
     path.lineTo(50, 10);
     path.lineTo(40, 25);
     path.lineTo(25, 20);
     path.lineTo(40, 40);
     path.lineTo(35, 75);
     path.lineTo(30, 85);
  }

  void _drawRoyalKing(Path path) {
    // Royal king with cross crown  
    path.moveTo(30, 85);
    path.lineTo(70, 85);
    path.lineTo(65, 75);
    path.lineTo(65, 40);
    path.lineTo(60, 35);
    path.lineTo(60, 25);
    // Crown
    path.lineTo(55, 25);
    path.lineTo(55, 15);
    path.lineTo(52, 15);
    path.lineTo(52, 10);
    path.lineTo(48, 10);
    path.lineTo(48, 15);
    path.lineTo(45, 15);
    path.lineTo(45, 25);
    path.lineTo(40, 25);
    path.lineTo(40, 35);
    path.lineTo(35, 40);
    path.lineTo(35, 75);
    path.lineTo(30, 85);
  }

  void _drawKing(Path path) {
    // Alias for royal king
    _drawRoyalKing(path);
  }

  void _drawHighlight(Path path, String pieceType) {
    // Add subtle highlight to top-left for 3D effect
    switch (pieceType) {
      case 'pawn':
        path.addOval(Rect.fromCircle(center: const Offset(45, 22), radius: 6));
        break;
      case 'rook':
        path.addRect(const Rect.fromLTWH(32, 18, 15, 12));
        break;
      case 'knight':
        path.addOval(Rect.fromCircle(center: const Offset(45, 25), radius: 8));
        break;
      case 'bishop':
        path.addOval(Rect.fromCircle(center: const Offset(45, 18), radius: 5));
        break;
      case 'queen':
        path.addOval(Rect.fromCircle(center: const Offset(45, 15), radius: 6));
        break;
      case 'king':
        path.addOval(Rect.fromCircle(center: const Offset(45, 18), radius: 6));
        break;
    }
  }

  void _drawDetails(Canvas canvas, Color color) {
    // Eyes for knight/King
    if (piece.type == 'knight' || piece.type == 'king') {
       // canvas.drawCircle(const Offset(45, 30), 2, paint);
    }
    
    // Bishop slot
    if (piece.type == 'bishop') {
       canvas.drawLine(const Offset(50, 20), const Offset(50, 40), Paint()..color=color..strokeWidth=2);
       canvas.drawLine(const Offset(40, 30), const Offset(60, 30), Paint()..color=color..strokeWidth=2);
    }
  }

  @override
  bool shouldRepaint(covariant PiecePainter oldDelegate) {
    return oldDelegate.piece.type != piece.type || oldDelegate.piece.owner != piece.owner;
  }
}
