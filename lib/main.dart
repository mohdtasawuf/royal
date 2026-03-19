import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'dart:async';
import 'package:flutter_app/game_view.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/screens/intro_screen.dart';
import 'package:flutter_app/screens/pause_menu.dart';
import 'package:flutter_app/services/audio_manager.dart';
import 'package:flutter_app/services/game_storage.dart';
import 'package:flutter_app/services/theme_controller.dart';
import 'package:flutter_app/services/ads_manager.dart';
import 'package:flutter_app/services/app_state_manager.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AudioManager().init();
  await AdsManager().initialize();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ThemeController())],
      child: const GameApp(),
    ),
  );
}

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    return MaterialApp(
      title: "King's Rebellion",
      debugShowCheckedModeBanner: false,
      theme: themeController.getThemeData(),
      home: const IntroScreen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GameScreen
// ─────────────────────────────────────────────────────────────────────────────

class GameScreen extends StatefulWidget {
  final bool aiEnabled;
  final AIDifficulty? aiDifficulty;
  final bool loadSaved;

  // Career Mode
  final bool isCareerMode;
  final int careerLevel;
  final int currentPoints;

  const GameScreen({
    super.key,
    this.aiEnabled = false,
    this.aiDifficulty,
    this.loadSaved = false,
    this.isCareerMode = false,
    this.careerLevel = 1,
    this.currentPoints = 0,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final BoardFlameGame game;
  bool _isPaused = false;
  final GameStorage _storage = GameStorage();

  // End state
  int _pointsDelta = 0;
  String _endStatus = '';
  String _medalEarned = ''; // 'gold', 'silver', or ''
  bool _isStalemate = false;

  bool _forcePop = false;
  bool _canCreateGame = false;

  Timer? _resultTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    game = BoardFlameGame();
    if (widget.aiEnabled && widget.aiDifficulty != null) {
      game.enableAI(widget.aiDifficulty!);
    }

    _start();
  }

  Future<void> _start() async {
    // Step 1: allow GameWidget to render (triggers onLoad() which adds boardComponent
    // and completes the game.boardReady Completer).
    if (mounted) setState(() => _canCreateGame = true);

    // Step 2: wait for boardComponent to be mounted inside onLoad().
    await game.boardReady.future;

    // Step 3: now it is safe to call initStandardGame() or loadState() because
    // boardComponent exists and _refreshPieces() will succeed.
    await _checkLoadGame();

    // Step 4: start gameplay music. playGameplayMusic() already handles stopping
    // the previous track before switching.
    await AudioManager().playGameplayMusic();
    debugPrint('GAMEPLAY_MUSIC_STARTED_FROM_INIT');
  }

  Future<void> _checkLoadGame() async {
    debugPrint(
      'CHECK_LOAD_GAME loadSaved=${widget.loadSaved} '
      'aiEnabled=${widget.aiEnabled} '
      'difficulty=${widget.aiDifficulty?.name} '
      'isCareer=${widget.isCareerMode}',
    );
    if (!widget.loadSaved) {
      debugPrint('NO SAVE FOUND');
      game.initStandardGame();
      debugPrint('BOARD_INIT_STANDARD');
      final pieces =
          game.state.board.grid
              .expand((r) => r)
              .where((p) => p != null)
              .toList();
      debugPrint(
        'BOARD POSITIONS: ${pieces.map((p) => "${p!.type}:${p.owner}").toList()}',
      );
      return;
    }

    final savedState = await GameStorage.instance.loadGame();
    if (savedState != null) {
      // BUG 2 FIX: enableAI() MUST be called before loadState() so that
      // loadState() sees aiEnabled==true and correctly calls _scheduleAIMove()
      // if the saved turn belongs to the AI.
      if (widget.aiEnabled && widget.aiDifficulty != null) {
        game.enableAI(widget.aiDifficulty!);
        debugPrint('AI_ENABLED_BEFORE_LOAD');
      }

      game.loadState(savedState);
      debugPrint('BOARD_INIT_FROM_SAVE');

      final pieces =
          game.state.board.grid
              .expand((r) => r)
              .where((p) => p != null)
              .toList();
      debugPrint(
        'BOARD POSITIONS: ${pieces.map((p) => "${p!.type}:${p.owner}").toList()}',
      );
    } else {
      debugPrint('NO SAVE FOUND');
      game.initStandardGame();
      debugPrint('BOARD_INIT_STANDARD');
      final pieces =
          game.state.board.grid
              .expand((r) => r)
              .where((p) => p != null)
              .toList();
      debugPrint(
        'BOARD POSITIONS: ${pieces.map((p) => "${p!.type}:${p.owner}").toList()}',
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // FIX 4: do NOT call stopMusic() here — game_view.dart's onRemove() already
    // calls AudioManager().stopMusic() as the authoritative single call site.
    _resultTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (!_isPaused && !game.paused) _onPause();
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

  int _kingEnergy(BoardFlameGame game, String owner) {
    for (final row in game.state.board.grid) {
      for (final piece in row) {
        if (piece != null && piece.owner == owner && piece.type == 'king') {
          return piece.energy;
        }
      }
    }
    return 0;
  }

  // ─── Game End ──────────────────────────────────────────────────────────────

  bool _endHandled = false;
  bool _endQueued = false;

  void _handleGameEnd(String winner, bool isStalemate) {
    if (_endHandled) return;
    _endHandled = true;
    _endQueued = false;

    // Clear saved session on game end
    _storage.clearSavedGame();

    final bool isDraw = winner == 'Draw';
    final bool isWin = winner == 'white';

    if (isDraw) {
      AudioManager().playDefeat();
    } else if (isWin) {
      AudioManager().playVictory();
    } else {
      AudioManager().playDefeat();
    }

    if (widget.isCareerMode) {
      if (isDraw) {
        if (mounted) {
          setState(() {
            _endStatus = 'DRAW';
          });
        }
      } else {
        _calculateCareerResult(winner, isStalemate);
      }
    } else {
      if (mounted) {
        setState(() {
          if (isDraw) {
            _endStatus = 'DRAW';
          } else if (isWin) {
            _endStatus = 'VICTORY';
          } else {
            _endStatus = 'DEFEAT';
          }
        });
      }
    }

    _resultTimer = Timer(const Duration(seconds: 3), () async {
      await AdsManager().showInterstitial();
      await _storage.clearSavedGame();
      AudioManager().stopResultAudio();
      if (mounted) {
        setState(() {
          _endStatus = '';
          _forcePop = true;
        });
        Navigator.pop(context);
        AudioManager().playMenuMusic();
      }
    });
  }

  Future<void> _calculateCareerResult(String winner, bool isStalemate) async {
    final base = 100 * widget.careerLevel;
    int delta = 0;
    String status = '';
    String medal = '';

    if (winner == 'white') {
      // brief.txt hierarchy: anti-stalemate > material annihilation
      if (isStalemate) {
        delta = 2 * base; // highest impact
        status = 'ANTI-STALEMATE VICTORY';
        medal = 'gold';
      } else {
        delta = base; // secondary
        status = 'VICTORY';
        medal = 'silver';
      }

      await _storage.recordCareerResult(
        isWin: true,
        isStalemate: isStalemate,
        level: widget.careerLevel,
        pointsDelta: delta,
      );
    } else {
      // Loss — no draw exists per brief.txt
      delta = -base;
      status = 'DEFEAT';

      await _storage.recordCareerResult(
        isWin: false,
        isStalemate: false,
        level: widget.careerLevel,
        pointsDelta: delta,
      );
    }

    if (mounted) {
      setState(() {
        _pointsDelta = delta;
        _endStatus = status;
        _medalEarned = medal;
        _isStalemate = isStalemate;
      });
    }
  }

  // ─── Save & Quit ──────────────────────────────────────────────────────────

  Future<void> _onSaveAndQuit() async {
    await GameStorage.instance.saveGame(game.state);
    await GameStorage.instance.saveSessionContext(
      aiEnabled: widget.aiEnabled,
      aiDifficulty: widget.aiDifficulty,
      isCareerMode: widget.isCareerMode,
      careerLevel: widget.careerLevel,
      currentPoints: widget.currentPoints,
    );

    if (mounted) {
      setState(() => _forcePop = true);
      Future.microtask(() => Navigator.pop(context));
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _forcePop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onPause();
      },
      child: Scaffold(
        body: Stack(
          children: [
            Container(color: Colors.black),

            Container(color: Colors.black.withOpacity(0.3)),

            // Layer: Game + overlays
            Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      GameWidget<BoardFlameGame>(
                        game: game,
                        overlayBuilderMap: {
                          'GameOver': (context, game) {
                            if (_endStatus.isEmpty && !_endQueued) {
                              _endQueued = true;
                              final winner = game.state.winner ?? '';
                              // Determine if it was anti-stalemate
                              // The engine sets winner when legalMoves is empty (stalemate)
                              // OR when opponent has no pieces (material annihilation).
                              // We detect stalemate by checking if opponent still has pieces.
                              bool isStale = false;
                              if (winner.isNotEmpty && winner != 'Draw') {
                                final loser =
                                    winner == 'white' ? 'black' : 'white';
                                bool loserHasPieces = false;
                                for (var row in game.state.board.grid) {
                                  for (var p in row) {
                                    if (p != null && p.owner == loser) {
                                      loserHasPieces = true;
                                      break;
                                    }
                                  }
                                  if (loserHasPieces) break;
                                }
                                // If loser still has pieces — they ran out of moves → anti-stalemate
                                isStale = loserHasPieces;
                              }
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted) return;
                                _handleGameEnd(winner, isStale);
                              });
                            }
                            return _buildGameOverOverlay(context);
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
                                    final whiteEnergy = _kingEnergy(
                                      game,
                                      'white',
                                    );
                                    final blackEnergy = _kingEnergy(
                                      game,
                                      'black',
                                    );
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black87.withOpacity(0.72),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color:
                                              isWhite
                                                  ? Colors.amber
                                                  : Colors.grey,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "${player.toUpperCase()}'S TURN",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  isWhite
                                                      ? Colors.amber
                                                      : Colors.grey[300],
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white24,
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.flash_on_rounded,
                                                  color: Colors.amber,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "WHITE KING: $whiteEnergy/20",
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                const Icon(
                                                  Icons.flash_on_rounded,
                                                  color: Colors.lightBlueAccent,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "BLACK KING: $blackEnergy/20",
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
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
                                  border: Border.all(
                                    color: Colors.amber.withOpacity(0.6),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.amber,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'AI Thinking…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        },
                        initialActiveOverlays: const ['TurnIndicator'],
                      ),
                      if (_isPaused)
                        PauseMenu(
                          onResume: _onResume,
                          onQuit: () async {
                            await _storage.clearSavedGame();
                            setState(() => _forcePop = true);
                            Future.microtask(() => Navigator.pop(context));
                          },
                          onSaveAndQuit: _onSaveAndQuit,
                        ),
                    ],
                  ),
                ),
                // Banner Ad
                Container(
                  color: Colors.black,
                  width: double.infinity,
                  child: Center(child: AdsManager().getBannerWidget()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Premium Game Over Overlay ────────────────────────────────────────────

  Widget _buildGameOverOverlay(BuildContext context) {
    final isVictory = _endStatus.contains('VICTORY');
    final isDraw = _endStatus.contains('DRAW');
    final isAntiStalemate = _endStatus.contains('ANTI-STALEMATE');

    final Color primaryColor =
        isDraw
            ? Colors.lightBlueAccent
            : (isVictory
                ? (isAntiStalemate
                    ? const Color(0xFFFFD700)
                    : const Color(0xFFFFA500))
                : const Color(0xFFE53935));
    final String title =
        isDraw
            ? 'DRAW'
            : (isVictory
                ? (isAntiStalemate ? 'TRIUMPH' : 'VICTORY')
                : 'DEFEAT');

    return Material(
      color: Colors.black.withOpacity(0.76),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.3,
                colors: [
                  primaryColor.withOpacity(0.22),
                  const Color(0xFF060708),
                ],
              ),
            ),
          ),
          IgnorePointer(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset('assets/images/icon.png', fit: BoxFit.cover),
            ),
          ),
          if (isVictory)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                      painter: _ParticlePainter(
                        color: primaryColor,
                        isVictory: true,
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .fadeIn(duration: 300.ms)
                    .then(delay: 500.ms)
                    .fadeOut(duration: 400.ms)
                    .then(delay: 300.ms)
                    .fadeIn(duration: 350.ms),
              ),
            ),
          if (isVictory) ...[
            Positioned(
              top: 140,
              left: 32,
              child: Icon(
                    Icons.auto_awesome,
                    color: Colors.amberAccent.withOpacity(0.75),
                    size: 26,
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 700.ms,
                    begin: const Offset(0.6, 0.6),
                    end: const Offset(1.3, 1.3),
                  )
                  .fadeIn(duration: 250.ms)
                  .fadeOut(duration: 250.ms),
            ),
            Positioned(
              top: 170,
              right: 34,
              child: Icon(
                    Icons.auto_awesome,
                    color: Colors.orangeAccent.withOpacity(0.8),
                    size: 30,
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 900.ms,
                    begin: const Offset(0.7, 0.7),
                    end: const Offset(1.35, 1.35),
                  )
                  .fadeIn(duration: 250.ms)
                  .fadeOut(duration: 300.ms),
            ),
            Positioned(
              bottom: 190,
              left: 52,
              child: Icon(
                    Icons.auto_awesome,
                    color: Colors.yellowAccent.withOpacity(0.7),
                    size: 24,
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 800.ms,
                    begin: const Offset(0.65, 0.65),
                    end: const Offset(1.25, 1.25),
                  )
                  .fadeIn(duration: 260.ms)
                  .fadeOut(duration: 260.ms),
            ),
          ],
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.68),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: primaryColor.withOpacity(0.72),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.35),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildResultIcon(isVictory, isAntiStalemate, primaryColor)
                      .animate()
                      .scale(duration: 450.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 14),
                  Text(
                        title,
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 260.ms)
                      .slideY(begin: 0.15, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultIcon(bool isVictory, bool isAntiStalemate, Color color) {
    if (isVictory) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.4), blurRadius: 30),
              ],
            ),
          ),
          Icon(
            isAntiStalemate ? Icons.bolt_rounded : Icons.emoji_events_rounded,
            color: color,
            size: 60,
          ),
        ],
      );
    } else {
      return Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red.withOpacity(0.1),
              border: Border.all(color: Colors.red.withOpacity(0.4), width: 2),
              boxShadow: [
                BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 30),
              ],
            ),
          ),
          const Icon(Icons.shield_outlined, color: Color(0xFFE53935), size: 60),
        ],
      );
    }
  }

  Widget _buildCareerStats(Color accent) {
    final newTotal = widget.currentPoints + _pointsDelta;
    return Column(
      children: [
        // Medal
        if (_medalEarned.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _medalEarned == 'gold'
                    ? Icons.workspace_premium_rounded
                    : Icons.military_tech_rounded,
                color:
                    _medalEarned == 'gold'
                        ? const Color(0xFFFFD700)
                        : const Color(0xFFC0C0C0),
                size: 36,
              ),
              const SizedBox(width: 10),
              Text(
                _medalEarned == 'gold'
                    ? 'GOLD MEDAL EARNED'
                    : 'SILVER MEDAL EARNED',
                style: TextStyle(
                  color:
                      _medalEarned == 'gold'
                          ? const Color(0xFFFFD700)
                          : const Color(0xFFC0C0C0),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2, end: 0),
          const SizedBox(height: 16),
        ],

        // Points
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(
                '${_pointsDelta > 0 ? '+' : ''}$_pointsDelta',
                style: TextStyle(
                  color:
                      _pointsDelta >= 0 ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ).animate().scale(delay: 500.ms, duration: 400.ms),
              const SizedBox(height: 4),
              Text(
                'TOTAL: $newTotal PTS',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  letterSpacing: 1.5,
                ),
              ).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildGlowButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.35), blurRadius: 16),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Particle Painter (Victory confetti / Defeat embers) ─────────────────────

class _ParticlePainter extends CustomPainter {
  final Color color;
  final bool isVictory;
  static final _rng = math.Random(42);

  const _ParticlePainter({required this.color, required this.isVictory});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 60; i++) {
      final x = _rng.nextDouble() * size.width;
      final y = _rng.nextDouble() * size.height;
      final radius = _rng.nextDouble() * 3 + 1;
      final opacity = _rng.nextDouble() * 0.25 + 0.05;
      paint.color = color.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
