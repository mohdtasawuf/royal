import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_app/game_view.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/components/piece_component.dart';
import 'package:flutter_app/components/board_component.dart';
import 'package:flutter_app/services/audio_manager.dart';
import 'dart:async';

class MockAudioManager extends AudioManager {
  MockAudioManager() : super.test();
  // Override all methods to do nothing
  @override
  Future<void> init() async {}
  @override
  void toggleMusic() {}
  @override
  void toggleSfx() {}
  @override
  Future<void> playMenuMusic() async {}
  @override
  Future<void> playGameMusic() async {}
  @override
  Future<void> stopMusic() async {}
  @override
  void playMove() {}
  @override
  void playCapture() {}
  @override
  void playWin() {}
  @override
  void playLoss() {}
  @override
  void playIllegal() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  setUp(() {
    AudioManager.setMock(MockAudioManager());
  });

  testWidgets('Stress Test: 100 Consecutive Captures', (WidgetTester tester) async {
    final game = TestBoardGame();
    await tester.pumpWidget(
      GameWidget(
        game: game,
        overlayBuilderMap: {
          'GameOver': (context, game) => Container(),
          'AIThinking': (context, game) => Container(),
        },
      ),
    );
    await tester.pump(); // Trigger onLoad
    
    // Wait for onLoad
    await game.ready();

    debugPrint('Starting Stress Test...');
    
    for (int i = 0; i < 100; i++) {
       try {
         game.setupCaptureScenario();
         await tester.pump();
         
         final move = Move(0, 0, 0, 1); // Capture
         
         // Execute Move - Do not await directly as it blocks pump
         final moveFuture = game.testExecuteMove(move);
         
         // Advanced time for MoveEffect (300ms) + Capture Fade (200ms) + buffer
         // Pump repeatedly to ensure all frames are processed
         for(int k=0; k<10; k++) {
            await tester.pump(const Duration(milliseconds: 60));
         }
         
         // Now await the move future which should be complete
         await moveFuture;
         
         // Verify State
         expect(game.state.turnState, isNot(TurnState.animating));
         
         final pieces = game.boardComponent.children.whereType<PieceComponent>().toList();
         expect(pieces.length, 1, reason: 'Iteration $i: Should have 1 piece left');
         expect(pieces.first.xIndex, 0);
         expect(pieces.first.yIndex, 1);
         
         if (i % 10 == 0) debugPrint('Capture $i successful');
       } catch (e, stack) {
         debugPrint('FAILED at iteration $i: $e');
         debugPrint(stack.toString());
         rethrow;
       }
    }
  });
}

class TestBoardGame extends BoardFlameGame {
  // Override to avoid missing assets issues if possible, 
  // OR just provide dummy images if we can. 
  // Since we are not using flame_test's `images.add`, we might face issues.
  // Let's try to mock the PieceComponent loading or just accept standard loading if assets exist in test env.
  // Assuming assets are available to tester. If not, we override PieceComponent.onLoad.
  
  final Completer<void> _loadCompleter = Completer();
  Future<void> ready() => _loadCompleter.future;

  @override
  Future<void> onLoad() async {
    // Skip Audio init or mock it
    // super.onLoad() calls initStandardGame -> _refreshPieces
    // We want to control the board.
    
    boardComponent = BoardComponent();
    add(boardComponent);
    
    // Don't call super.onLoad to avoid standard game init
    _loadCompleter.complete();
  }
  
  void setupCaptureScenario() {
    // Clear board
    // Create new empty grid. Board is immutable but we can create new GameState with new Board.
    // Or just modify the existing grid since it is List<List>.
    // Let's create a new clean standard empty board for safety.
    final emptyGrid = List.generate(8, (_) => List<Piece?>.filled(8, null));
    state = GameState(board: Board(emptyGrid));
    
    boardComponent.children.whereType<PieceComponent>().forEach((p) => p.removeFromParent());
    
    // Add White Rook at 0,0
    final whiteRook = Piece(type: 'rook', owner: 'white');
    state.board.grid[0][0] = whiteRook;
    
    // Add Black Pawn at 0,1
    // Note: y is 1st index
    final blackPawn = Piece(type: 'pawn', owner: 'black');
    state.board.grid[1][0] = blackPawn;
    
    // Refresh visual pieces
    // We override _refreshPieces to use TestPieceComponent to avoid asset loading
    _refreshPieces();
  }
  
  @override
  void _refreshPieces() {
     boardComponent.children.whereType<PieceComponent>().forEach((p) => p.removeFromParent());
     
     for (int y = 0; y < 8; y++) {
       for (int x = 0; x < 8; x++) {
         final piece = state.board.on(x, y);
         if (piece != null) {
           final p = TestPieceComponent(piece: piece, xIndex: x, yIndex: y);
           p.position = boardComponent.getTileCenter(x, y);
           boardComponent.add(p);
         }
       }
     }
  }

  Future<void> testExecuteMove(Move move) async {
    // We need to call the protected _executeMove.
    // Since we are in the same library (part of test), we can't access private members of other libs easily 
    // unless we use specific tricks or if we made it public/protected.
    // But here we are importing 'package:flutter_app/game_view.dart'.
    // Dart doesn't have 'protected'. `_executeMove` is library-private.
    // WE CANNOT CALL `_executeMove` from here if it is private.
    
    // REFLECTION or CHANGE VISIBILITY.
    // For this task, I will change `_executeMove` to `executeMove` (public) in the source code 
    // OR just use `onPieceDrop` which calls it, but `onPieceDrop` does validation.
    // Validation requires valid move. Rook 0,0 to 0,1 is valid capture.
    
    await super.onPieceDrop(
       boardComponent.children.whereType<PieceComponent>().firstWhere((p) => p.xIndex == move.fromX && p.yIndex == move.fromY),
       boardComponent.getTileCenter(move.toX, move.toY)
    );
  }
}

class TestPieceComponent extends PieceComponent {
  TestPieceComponent({required super.piece, required super.xIndex, required super.yIndex});
  
  @override
  Future<void> onLoad() async {
    // Do nothing (don't load image)
  }
  
  @override
  void render(Canvas canvas) {
     // Draw rect
     canvas.drawRect(Rect.fromLTWH(0,0,50,50), Paint()..color = Colors.red);
  }
}
