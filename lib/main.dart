import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_app/game_view.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/screens/intro_screen.dart';
import 'package:flutter_app/screens/pause_menu.dart';
import 'services/audio_manager.dart';
import 'services/game_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AudioManager().init();
  runApp(const GameApp());
}

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Royal Conquest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1a1a1a),
        colorScheme: const ColorScheme.dark(
          primary: Colors.amber,
          secondary: Colors.amberAccent,
        ),
      ),
      home: const IntroScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  final bool aiEnabled;
  final AIDifficulty? aiDifficulty;
  final bool loadSaved;

  const GameScreen({
    super.key,
    this.aiEnabled = false,
    this.aiDifficulty,
    this.loadSaved = false,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final BoardFlameGame game;
  bool _isPaused = false;
  final GameStorage _storage = GameStorage();

  @override
  void initState() {
    super.initState();
    game = BoardFlameGame();
    if (widget.aiEnabled && widget.aiDifficulty != null) {
      game.enableAI(widget.aiDifficulty!);
    }
    _checkLoadGame();
  }
  
  Future<void> _checkLoadGame() async {
    if (widget.loadSaved) {
      final savedState = await _storage.loadGame();
      if (savedState != null) {
        game.loadState(savedState);
      }
    }
  }

  void _onPause() {
    setState(() {
      _isPaused = true;
      game.paused = true;
    });
  }

  void _onResume() {
    setState(() {
      _isPaused = false;
      game.paused = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onPause();
      },
      child: Scaffold(
        body: Stack(
          children: [
            GameWidget<BoardFlameGame>(
              game: game,
              overlayBuilderMap: {
                'GameOver': (context, game) {
                  _storage.clearSavedGame(); // Clear save on game over
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.amber, width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'GAME OVER',
                            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            game.state.winner == 'Draw'
                                ? 'Draw (100-move rule)'
                                : 'Winner: ${game.state.winner?.toUpperCase() ?? "UNKNOWN"}',
                            style: const TextStyle(color: Colors.amber, fontSize: 24),
                          ),
                          const SizedBox(height: 30),
                          Row(
                             mainAxisSize: MainAxisSize.min,
                             children: [
                               ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  onPressed: () {
                                    game.restartGame();
                                  },
                                  child: const Text('Restart'),
                                ),
                                const SizedBox(width: 20),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Menu'),
                                ),
                             ],
                          )
                        ],
                      ),
                    ),
                  );
                },
                'TurnIndicator': (context, game) {
                  return Positioned(
                    top: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ValueListenableBuilder(
                        valueListenable: game.activePlayerNotifier,
                        builder: (context, String player, _) {
                          final isWhite = player == 'white';
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isWhite ? Colors.white : Colors.grey, width: 1),
                            ),
                            child: Text(
                              "${player.toUpperCase()}'S TURN",
                              style: TextStyle(
                                fontSize: 16, 
                                fontWeight: FontWeight.bold, 
                                color: isWhite ? Colors.white : Colors.grey[400],
                                letterSpacing: 1.5,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                'AIThinking': (context, game) {
                  return Positioned(
                     bottom: 40,
                     right: 20,
                     child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.withAlpha(100)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 12),
                          Text(
                            'AI Thinking...',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              },
              initialActiveOverlays: const ['TurnIndicator'],
            ),
            // Pause Overlay
            if (_isPaused)
              PauseMenu(
                onResume: _onResume,
                onQuit: () {
                   _storage.clearSavedGame(); // Resign clears save
                  Navigator.pop(context);
                }, 
                onSaveAndQuit: () async {
                   await _storage.saveGame(game.state);
                   if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
