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

  void _drawKing(Path path) {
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
