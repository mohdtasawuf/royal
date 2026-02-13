import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:game_core/game_core.dart';

class ChessPiecePainter {
  static const double pieceSize = 45.0;
  
  static ui.Image createPieceImage(Piece piece) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = const Size(pieceSize, pieceSize);
    
    _drawPiece(canvas, piece, size);
    
    final picture = recorder.endRecording();
    final image = picture.toImageSync(pieceSize.toInt(), pieceSize.toInt());
    picture.dispose();
    
    return image;
  }
  
  static void _drawPiece(Canvas canvas, Piece piece, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final isWhite = piece.owner == 'white';
    
    // Colors
    final primaryColor = isWhite ? Colors.white : Colors.black87;
    final secondaryColor = isWhite ? Colors.black87 : Colors.white;
    final accentColor = isWhite ? Colors.amber[700]! : Colors.amber[900]!;
    
    // Draw base circle
    final basePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, size.width * 0.4, basePaint);
    
    // Draw border
    final borderPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    canvas.drawCircle(center, size.width * 0.4, borderPaint);
    
    // Draw piece symbol based on type
    final symbolPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    switch (piece.type.toLowerCase()) {
      case 'king':
        _drawKing(canvas, center, size, symbolPaint, accentColor);
        break;
      case 'queen':
        _drawQueen(canvas, center, size, symbolPaint, accentColor);
        break;
      case 'rook':
        _drawRook(canvas, center, size, symbolPaint, accentColor);
        break;
      case 'bishop':
        _drawBishop(canvas, center, size, symbolPaint, accentColor);
        break;
      case 'knight':
        _drawKnight(canvas, center, size, symbolPaint, accentColor);
        break;
      case 'pawn':
        _drawPawn(canvas, center, size, symbolPaint, accentColor);
        break;
    }
  }
  
  static void _drawKing(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw cross
    canvas.drawLine(
      Offset(center.dx - radius * 0.6, center.dy),
      Offset(center.dx + radius * 0.6, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.6),
      Offset(center.dx, center.dy + radius * 0.6),
      paint,
    );
    
    // Draw crown base
    final crownPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final path = Path();
    path.addRect(Rect.fromCenter(
      center: center,
      width: radius * 1.2,
      height: radius * 0.3,
    ));
    canvas.drawPath(path, crownPaint);
  }
  
  static void _drawQueen(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw crown points
    final crownPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final path = Path();
    final startY = center.dy - radius * 0.4;
    
    path.moveTo(center.dx - radius * 0.6, startY + radius * 0.4);
    path.lineTo(center.dx - radius * 0.6, startY);
    path.lineTo(center.dx - radius * 0.3, startY + radius * 0.2);
    path.lineTo(center.dx, startY);
    path.lineTo(center.dx + radius * 0.3, startY + radius * 0.2);
    path.lineTo(center.dx + radius * 0.6, startY);
    path.lineTo(center.dx + radius * 0.6, startY + radius * 0.4);
    path.close();
    
    canvas.drawPath(path, crownPaint);
    
    // Draw center dot
    canvas.drawCircle(center, radius * 0.15, paint);
  }
  
  static void _drawRook(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw castle-like top
    final rookPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final startY = center.dy - radius * 0.4;
    
    // Draw battlements
    canvas.drawLine(
      Offset(center.dx - radius * 0.6, startY + radius * 0.4),
      Offset(center.dx - radius * 0.6, startY),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius * 0.6, startY),
      Offset(center.dx - radius * 0.3, startY),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius * 0.3, startY),
      Offset(center.dx - radius * 0.3, startY - radius * 0.2),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius * 0.3, startY - radius * 0.2),
      Offset(center.dx, startY - radius * 0.2),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx, startY - radius * 0.2),
      Offset(center.dx, startY),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx, startY),
      Offset(center.dx + radius * 0.3, startY),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.3, startY),
      Offset(center.dx + radius * 0.3, startY - radius * 0.2),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.3, startY - radius * 0.2),
      Offset(center.dx + radius * 0.6, startY - radius * 0.2),
      rookPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.6, startY - radius * 0.2),
      Offset(center.dx + radius * 0.6, startY + radius * 0.4),
      rookPaint,
    );
    
    // Draw base line
    canvas.drawLine(
      Offset(center.dx - radius * 0.6, startY + radius * 0.4),
      Offset(center.dx + radius * 0.6, startY + radius * 0.4),
      rookPaint,
    );
  }
  
  static void _drawBishop(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw bishop hat (miter)
    final bishopPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final path = Path();
    final topY = center.dy - radius * 0.6;
    
    path.moveTo(center.dx, topY);
    path.lineTo(center.dx - radius * 0.4, center.dy + radius * 0.2);
    path.lineTo(center.dx + radius * 0.4, center.dy + radius * 0.2);
    path.close();
    
    canvas.drawPath(path, bishopPaint);
    
    // Draw cross on top
    canvas.drawLine(
      Offset(center.dx - radius * 0.15, topY),
      Offset(center.dx + radius * 0.15, topY),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, topY - radius * 0.15),
      Offset(center.dx, topY + radius * 0.15),
      paint,
    );
  }
  
  static void _drawKnight(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw simplified horse head
    final knightPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final path = Path();
    
    // Horse head shape
    path.moveTo(center.dx - radius * 0.4, center.dy + radius * 0.3);
    path.quadraticBezierTo(
      center.dx - radius * 0.5, center.dy - radius * 0.2,
      center.dx - radius * 0.2, center.dy - radius * 0.5,
    );
    path.quadraticBezierTo(
      center.dx + radius * 0.1, center.dy - radius * 0.4,
      center.dx + radius * 0.2, center.dy - radius * 0.2,
    );
    path.quadraticBezierTo(
      center.dx + radius * 0.3, center.dy,
      center.dx + radius * 0.4, center.dy + radius * 0.3,
    );
    path.lineTo(center.dx - radius * 0.4, center.dy + radius * 0.3);
    
    canvas.drawPath(path, knightPaint);
    
    // Draw eye
    canvas.drawCircle(
      Offset(center.dx - radius * 0.1, center.dy - radius * 0.2),
      2,
      paint,
    );
  }
  
  static void _drawPawn(Canvas canvas, Offset center, Size size, Paint paint, Color accentColor) {
    final radius = size.width * 0.25;
    
    // Draw simple pawn shape
    final pawnPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Draw circle head
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius * 0.2),
      radius * 0.3,
      pawnPaint,
    );
    
    // Draw base
    final baseRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.2),
      width: radius * 0.6,
      height: radius * 0.4,
    );
    canvas.drawRect(baseRect, pawnPaint);
  }
}
