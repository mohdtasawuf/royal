import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/game_view.dart';
import 'package:flutter_app/services/theme_controller.dart';
import 'piece_visuals.dart';

class PieceComponent extends PositionComponent
    with DragCallbacks, TapCallbacks, HasPaint {
  final Piece piece;
  final int xIndex;
  final int yIndex;

  // Visual state
  bool isSelected = false;
  double _energyGlowStrength = 0.0;

  @override
  Future<void> onLoad() async {
    // debugPrint('PieceComponent onLoad for ${piece.type}');
    await super.onLoad();
  }

  PieceComponent({
    required this.piece,
    required this.xIndex,
    required this.yIndex,
  }) {
    anchor = Anchor.center;
  }

  @override
  void render(Canvas canvas) {
    if (piece.type == 'king' && _energyGlowStrength > 0) {
      final glowPaint =
          Paint()
            ..color = Colors.amber.withOpacity(
              (_energyGlowStrength * 0.35).clamp(0, 0.35),
            )
            ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x * 0.62,
        glowPaint,
      );
    }

    // Custom Painting
    final painter = PiecePainter(
      piece: piece,
      size: size.x,
      style: ThemeController().currentPieceStyle,
    );
    painter.paint(canvas, size.toSize());

    // Selection Halo
    if (isSelected || isDragged) {
      final haloPaint =
          Paint()
            ..color = Colors.amber.withAlpha(150)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4;
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x / 2 - 2,
        haloPaint,
      );

      final glowPaint =
          Paint()
            ..color = Colors.amber.withAlpha(50)
            ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, glowPaint);
    }
  }

  Vector2? _dragStartPosition;

  @override
  void onTapUp(TapUpEvent event) {
    final game = findGame() as BoardFlameGame;
    game.onPieceTap(this);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _dragStartPosition = position.clone();
    isSelected = true;
    priority = 100;
    scale = Vector2.all(1.2); // Pop effect

    // Also notify game of select?
    // For hybrid, dragging overrides tapping.
    final game = findGame() as BoardFlameGame;
    game.onPieceTap(this); // Ensure it is marked selected
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    // isSelected = false; // Don't clear immediately, let drop logic handle?
    priority = 0;
    scale = Vector2.all(1.0);

    final game = findGame() as BoardFlameGame;
    game.onPieceDrop(this, position);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    isSelected = false;
    priority = 0;
    scale = Vector2.all(1.0);
    snapBack();
  }

  void snapBack() {
    if (_dragStartPosition != null) {
      position = _dragStartPosition!;
    }
  }

  Future<void> playKingEnergyDownPulse() async {
    if (piece.type != 'king') return;
    final completer = Completer<void>();
    add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(1.14),
          EffectController(duration: 0.08, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.12, curve: Curves.easeIn),
          onComplete: completer.complete,
        ),
      ]),
    );
    await completer.future;
  }

  Future<void> playKingEnergyUpGlow() async {
    if (piece.type != 'king') return;
    _energyGlowStrength = 1.0;
    final completer = Completer<void>();
    add(
      SequenceEffect(
        [
          ScaleEffect.to(
            Vector2.all(1.1),
            EffectController(duration: 0.1, curve: Curves.easeOut),
          ),
          ScaleEffect.to(
            Vector2.all(1.0),
            EffectController(duration: 0.18, curve: Curves.easeInOut),
          ),
        ],
        onComplete: () {
          _energyGlowStrength = 0.0;
          completer.complete();
        },
      ),
    );
    await completer.future;
  }

  Future<void> playKingPowerBreakEffect() async {
    if (piece.type != 'king') return;
    final completer = Completer<void>();
    _energyGlowStrength = 1.0;
    add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(1.28),
          EffectController(duration: 0.1, curve: Curves.easeOut),
        ),
        OpacityEffect.to(
          0.2,
          EffectController(duration: 0.12, curve: Curves.easeOut),
        ),
        OpacityEffect.to(
          1.0,
          EffectController(duration: 0.18, curve: Curves.easeIn),
        ),
        ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.14, curve: Curves.easeOut),
          onComplete: completer.complete,
        ),
      ]),
    );
    await completer.future;
    _energyGlowStrength = 0.0;
  }
}
