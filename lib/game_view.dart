import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart'; // Add this
import 'package:game_core/game_core.dart';
import 'package:flutter/material.dart';
import 'components/board_component.dart';
import 'components/piece_component.dart';
import 'components/move_indicator_component.dart';
import 'services/audio_manager.dart';
import 'dart:async';

class BoardFlameGame extends FlameGame {
  late final BoardComponent boardComponent;
  final GameEngine engine = GameEngine();
  GameState state = GameState(
    board: Board.fromGrid(
      List.generate(8, (_) => List<Piece?>.filled(8, null)),
    ),
  );

  final ValueNotifier<String> activePlayerNotifier = ValueNotifier('white');
  final ValueNotifier<bool> aiThinkingNotifier = ValueNotifier(false);

  bool aiEnabled = false;
  String aiPlayer = 'black';
  AIPlayer? ai;

  @override
  Color backgroundColor() => const Color(0xFF1a1a1a); // Darker background

  bool _initialStateSet = false;

  // Completer that signals when boardComponent is mounted and ready to render pieces.
  final Completer<void> _boardReady = Completer<void>();
  Completer<void> get boardReady => _boardReady;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    boardComponent = BoardComponent();
    boardComponent.anchor = Anchor.center;
    boardComponent.position = size / 2;
    add(boardComponent);

    debugPrint('BOARD_READY_AWAITING_INIT');
    // Signal that boardComponent is mounted. _checkLoadGame() will now call
    // either initStandardGame() or loadState() — never from onLoad() itself.
    _boardReady.complete();
  }

  @override
  void onRemove() {
    AudioManager().stopMusic();
    super.onRemove();
  }

  void restartGame() {
    initStandardGame();
  }

  void loadState(GameState loadedState) {
    // Called by _checkLoadGame() AFTER boardReady.future completes, so
    // boardComponent is guaranteed to be mounted. Safe to call _refreshPieces() immediately.
    state = loadedState;
    activePlayerNotifier.value = state.activePlayer;
    _initialStateSet = true;
    _refreshPieces();
    if (aiEnabled && state.activePlayer == aiPlayer) {
      _scheduleAIMove();
    }
    overlays.remove('GameOver');
  }

  void initStandardGame() {
    state = GameState(board: Board.standard());
    _refreshPieces();
    activePlayerNotifier.value = state.activePlayer;
    overlays.remove('GameOver');
    _initialStateSet = true;
  }

  void enableAI(AIDifficulty difficulty, {String player = 'black'}) {
    aiEnabled = true;
    aiPlayer = player;
    ai = AIPlayer(difficulty);
    if (state.activePlayer == aiPlayer &&
        state.turnState != TurnState.gameOver) {
      _scheduleAIMove();
    }
  }

  void disableAI() {
    aiEnabled = false;
    ai = null;
  }

  void _scheduleAIMove() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (state.activePlayer == aiPlayer &&
          state.turnState != TurnState.gameOver) {
        _executeAIMove();
      }
    });
  }

  Future<void> _executeAIMove() async {
    if (ai == null) return;

    aiThinkingNotifier.value = true;
    overlays.add('AIThinking');

    Future.delayed(const Duration(milliseconds: 100), () async {
      final move = ai!.computeMove(state);
      aiThinkingNotifier.value = false;
      overlays.remove('AIThinking');

      if (move != null) {
        await _executeMove(move);
      }
    });
  }

  void _refreshPieces() {
    boardComponent.children.whereType<PieceComponent>().forEach(
      (p) => p.removeFromParent(),
    );

    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final piece = state.board.on(x, y);
        if (piece != null) {
          final p = PieceComponent(piece: piece, xIndex: x, yIndex: y);
          p.size = Vector2(BoardComponent.tileSize, BoardComponent.tileSize);
          p.position = boardComponent.getTileCenter(x, y);
          boardComponent.add(p);
        }
      }
    }
  }

  PieceComponent? selectedPiece;

  void onPieceTap(PieceComponent piece) {
    if (state.turnState == TurnState.gameOver ||
        state.turnState == TurnState.animating)
      return;
    if (aiEnabled && activePlayerNotifier.value == aiPlayer) return;
    if (piece.piece.owner != state.activePlayer) {
      // Attempt capture if we have a selected piece
      if (selectedPiece != null) {
        _tryMove(
          selectedPiece!,
          Vector2(piece.xIndex.toDouble(), piece.yIndex.toDouble()),
        );
      }
      return;
    }

    if (selectedPiece == piece) {
      _deselectPiece();
    } else {
      _selectPiece(piece);
    }
  }

  void onBoardTap(Vector2 gridCoords) {
    if (state.turnState == TurnState.gameOver ||
        state.turnState == TurnState.animating)
      return;
    if (selectedPiece == null) return;

    _tryMove(selectedPiece!, gridCoords);
  }

  void _selectPiece(PieceComponent piece) {
    if (selectedPiece != null) {
      selectedPiece!.isSelected = false;
    }
    selectedPiece = piece;
    selectedPiece!.isSelected = true;
    _showMoveIndicators(piece);
  }

  void _deselectPiece() {
    if (selectedPiece != null) {
      selectedPiece!.isSelected = false;
      selectedPiece = null;
    }
    _hideMoveIndicators();
  }

  void _showMoveIndicators(PieceComponent piece) {
    _hideMoveIndicators();

    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final move = Move(piece.xIndex, piece.yIndex, x, y);
        if (engine.validateMove(state, move)) {
          final isCapture = state.board.on(x, y) != null;
          final indicator = MoveIndicatorComponent(
            type: isCapture ? IndicatorType.capture : IndicatorType.move,
            position: boardComponent.getTileCenter(x, y),
            size: BoardComponent.tileSize,
          );
          boardComponent.add(indicator);
        }
      }
    }
  }

  void _hideMoveIndicators() {
    boardComponent.children.whereType<MoveIndicatorComponent>().forEach(
      (i) => i.removeFromParent(),
    );
  }

  void _tryMove(PieceComponent piece, Vector2 targetGrid) {
    final move = Move(
      piece.xIndex,
      piece.yIndex,
      targetGrid.x.toInt(),
      targetGrid.y.toInt(),
    );

    if (engine.validateMove(state, move)) {
      _executeMove(move);
      _deselectPiece();
    } else {
      // Invalid move
      AudioManager().playIllegal(); // Optional
      _deselectPiece();
    }
  }

  Future<void> _executeMove(Move move) async {
    debugPrint(
      '[MOVE] onMove called: from (${move.fromX},${move.fromY}) to (${move.toX},${move.toY})',
    );

    // 1. Set animating state to block interactions
    state = state.copyWith(turnState: TurnState.animating);

    // 2. Find moving piece component
    final movingPiece = boardComponent.children
        .whereType<PieceComponent>()
        .firstWhere(
          (p) => p.xIndex == move.fromX && p.yIndex == move.fromY,
          orElse: () {
            debugPrint(
              '[ERROR] Moving piece not found at ${move.fromX}, ${move.fromY}',
            );
            throw Exception('Moving piece not found');
          },
        );

    // 3. Identify if this is a capture
    final isCapture = state.board.on(move.toX, move.toY) != null;
    PieceComponent? capturedPiece;

    if (isCapture) {
      capturedPiece = boardComponent.children
          .whereType<PieceComponent>()
          .firstWhere(
            (p) => p.xIndex == move.toX && p.yIndex == move.toY,
            orElse: () {
              debugPrint(
                '[ERROR] Captured piece expected at ${move.toX}, ${move.toY} but not found',
              );
              throw Exception('Captured piece not found');
            },
          );
      debugPrint(
        '[CAPTURE] Piece captured: ${capturedPiece.piece.type} at ${move.toX}, ${move.toY}',
      );
    }

    // 4. Start Move Animation
    final targetPos = boardComponent.getTileCenter(move.toX, move.toY);
    final moveCompleter = Completer<void>();

    final moveEffect = MoveEffect.to(
      targetPos,
      EffectController(duration: 0.3, curve: Curves.easeInOut),
      onComplete: () {
        moveCompleter.complete();
      },
    );
    movingPiece.add(moveEffect);

    // Audio
    if (isCapture) {
      AudioManager().playCapture();
    } else {
      AudioManager().playMoveSfx();
    }

    // Wait for move to complete
    await moveCompleter.future;

    // 5. Animate Capture (if applicable)
    if (isCapture && capturedPiece != null) {
      final captureCompleter = Completer<void>();

      // Capture effect: Fade out + Scale down
      final fadeEffect = OpacityEffect.fadeOut(
        EffectController(duration: 0.2, curve: Curves.easeOut),
      );
      final scaleEffect = ScaleEffect.to(
        Vector2.all(0.5),
        EffectController(duration: 0.2, curve: Curves.easeOut),
        onComplete: () {
          captureCompleter.complete();
        },
      );

      capturedPiece.add(fadeEffect);
      capturedPiece.add(scaleEffect);

      await captureCompleter.future;
      debugPrint(
        '[CAPTURE] Animation complete for ${capturedPiece.piece.type}',
      );
    }

    // 6. Update Board State via Engine
    debugPrint('[STATE] Updating board state...');
    final preMovePiece = state.board.on(move.fromX, move.fromY);
    final newState = engine.computeNextState(state, move);

    if (preMovePiece != null && preMovePiece.type == 'king') {
      final movedKing = newState.board.on(move.toX, move.toY);
      if (movedKing != null && movedKing.type == 'king') {
        await _playKingEnergyFeedback(
          movingPiece: movingPiece,
          before: preMovePiece,
          after: movedKing,
        );
      }
    }

    state = newState;
    activePlayerNotifier.value = state.activePlayer;
    debugPrint('[TURN] Switching to ${state.activePlayer}');

    // 7. Refresh UI
    _refreshPieces();

    // 8. Handle Game End or AI

    if (state.turnState == TurnState.gameOver) {
      // Audio managed by main.dart overlay builder to avoid double-play
      overlays.add('GameOver');
    } else if (aiEnabled && state.activePlayer == aiPlayer) {
      debugPrint('[AI] Triggering AI move calculation');
      _scheduleAIMove();
    }
  }

  Future<void> _playKingEnergyFeedback({
    required PieceComponent movingPiece,
    required Piece before,
    required Piece after,
  }) async {
    final brokeNow =
        !before.extendedMovementDisabled && after.extendedMovementDisabled;
    final energyDecreased = after.energy < before.energy;
    final energyIncreased = after.energy > before.energy;

    if (brokeNow) {
      AudioManager().playPowerBreak();
      await movingPiece.playKingPowerBreakEffect();
      return;
    }
    if (energyDecreased) {
      AudioManager().playPowerDown();
      await movingPiece.playKingEnergyDownPulse();
    }
    if (energyIncreased) {
      AudioManager().playPowerUp();
      await movingPiece.playKingEnergyUpGlow();
    }
  }

  Future<void> onPieceDrop(PieceComponent piece, Vector2 dropPosition) async {
    if (state.turnState == TurnState.gameOver) {
      piece.snapBack();
      return;
    }

    if (aiEnabled && piece.piece.owner == aiPlayer) {
      piece.snapBack();
      return;
    }

    final gridCoords = boardComponent.pointToGrid(dropPosition);

    if (gridCoords.x == -1) {
      piece.snapBack();
      return;
    }

    final move = Move(piece.xIndex, piece.yIndex, gridCoords.x, gridCoords.y);

    if (engine.validateMove(state, move)) {
      await _executeMove(move);
    } else {
      piece.snapBack();
    }
  }
}
