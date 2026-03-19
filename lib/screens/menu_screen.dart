import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/services/audio_manager.dart';
import 'package:flutter_app/services/game_storage.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/screens/settings_screen.dart';
import 'package:flutter_app/screens/career_selection_screen.dart';
import 'package:flutter_app/screens/how_to_play_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    // First entry: start menu music
    AudioManager().playMenuMusic();
    _checkSessions();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  bool _hasSavedGame = false;

  Future<void> _checkSessions() async {
    final hasSave = await GameStorage.instance.hasSavedGame();
    if (mounted) {
      setState(() {
        _hasSavedGame = hasSave;
      });
    }
  }

  Future<void> _navigateToGame({
    bool loadSaved = false,
    bool aiEnabled = false,
    AIDifficulty? difficulty,
    bool isCareer = false,
    int careerLevel = 1,
    int careerPoints = 0,
  }) async {
    await AudioManager().stopMusic();
    await Navigator.push(
      context,
      _pageRoute(
        GameScreen(
          aiEnabled: aiEnabled,
          aiDifficulty: difficulty,
          loadSaved: loadSaved,
          isCareerMode: isCareer,
          careerLevel: careerLevel,
          currentPoints: careerPoints,
        ),
      ),
    );
    if (!mounted) return;
    // Restart menu music on every return — initState() does NOT re-fire
    // for widgets already on the Navigator stack.
    AudioManager().playMenuMusic();
    _checkSessions();
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final should = await showDialog<bool>(
          context: context,
          builder: (_) => _buildExitDialog(),
        );
        if (should == true) SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // ── Animated 3D chess board background ──────────────────────────
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bgController,
                builder: (context, _) {
                  final angle = _bgController.value * 2 * math.pi;
                  return Transform(
                    alignment: Alignment.center,
                    transform:
                        Matrix4.identity()
                          ..setEntry(3, 2, 0.0015) // Subtle perspective
                          ..rotateX(1.1) // Tilt
                          ..rotateZ(
                            angle,
                          ), // Spin (appears as Y rotation when tilted)
                    child: Transform.scale(
                      scale: 2.0, // Scale up to cover edges while rotating
                      child: CustomPaint(
                        painter: _CinematicBoardPainter(
                          progress: _bgController.value,
                          size: size,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Gradient overlay & shadow for depth ──────────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.4),
                    radius: 1.6,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.black.withOpacity(0.93),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),

            // ── Content ───────────────────────────────────────────────────
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),

                        const SizedBox(height: 60),

                        // Title
                        ShaderMask(
                              shaderCallback:
                                  (bounds) => const LinearGradient(
                                    colors: [
                                      Color(0xFFFFE57F),
                                      Color(0xFFFFD700),
                                      Color(0xFFFFA000),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                              child: const Text(
                                "KING'S REBELLION",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 5,
                                  height: 1,
                                ),
                              ),
                            )
                            .animate()
                            .fadeIn(duration: 800.ms, delay: 200.ms)
                            .slideY(begin: -0.15, end: 0)
                            .shimmer(
                              duration: 2500.ms,
                              delay: 1000.ms,
                              color: Colors.white38,
                            ),

                        const SizedBox(height: 10),

                        // Subtitle — exact from brief.txt
                        const Text(
                              'New Era of Chess Begins',
                              style: TextStyle(
                                fontSize: 15,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFFFFCC80),
                                letterSpacing: 2,
                              ),
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .fadeIn(delay: 600.ms, duration: 600.ms)
                            .shimmer(
                              duration: 3000.ms,
                              delay: 1500.ms,
                              color: Colors.amber.withOpacity(0.4),
                            ),

                        const SizedBox(height: 48),

                        // ── Menu buttons ───────────────────────────────────
                        _buildButton(
                          label: 'CAREER MODE',
                          icon: Icons.military_tech_rounded,
                          color: const Color(0xFFFFD700),
                          delay: 600,
                          onPressed:
                              () => Navigator.push(
                                context,
                                _pageRoute(const CareerSelectionScreen()),
                              ).then((_) => _checkSessions()),
                        ),

                        const SizedBox(height: 16),

                        if (_hasSavedGame) ...[
                          _buildButton(
                            label: 'RESUME SAVED GAME',
                            icon: Icons.restore_rounded,
                            color: Colors.tealAccent,
                            delay: 650,
                            onPressed: () async {
                              final hasSave =
                                  await GameStorage.instance.hasSavedGame();
                              if (!hasSave || !mounted) return;
                              final session =
                                  await GameStorage.instance
                                      .loadSessionContext();
                              debugPrint(
                                'RESUME_CONTEXT aiEnabled=${session.aiEnabled} '
                                'difficulty=${session.aiDifficulty?.name} '
                                'isCareer=${session.isCareerMode} '
                                'careerLevel=${session.careerLevel} '
                                'points=${session.currentPoints}',
                              );
                              _navigateToGame(
                                loadSaved: true,
                                aiEnabled: session.aiEnabled,
                                difficulty: session.aiDifficulty,
                                isCareer: session.isCareerMode,
                                careerLevel: session.careerLevel,
                                careerPoints: session.currentPoints,
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                        ],

                        _buildButton(
                          label: 'PLAY VS AI',
                          icon: Icons.smart_toy_rounded,
                          color: const Color(0xFF64B5F6),
                          delay: 700,
                          onPressed: () => _showAIDifficultyDialog(context),
                        ),

                        const SizedBox(height: 16),

                        _buildButton(
                          label: '2 PLAYER LOCAL',
                          icon: Icons.people_alt_rounded,
                          color: const Color(0xFFAB47BC),
                          delay: 800,
                          onPressed: () => _navigateToGame(),
                        ),

                        const SizedBox(height: 16),

                        _buildButton(
                          label: 'SETTINGS',
                          icon: Icons.settings_rounded,
                          color: Colors.white38,
                          delay: 900,
                          onPressed:
                              () => Navigator.push(
                                context,
                                _pageRoute(const SettingsScreen()),
                              ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                              width: double.infinity,
                              height: 64,
                              child: GestureDetector(
                                onTap:
                                    () => Navigator.push(
                                      context,
                                      _pageRoute(const HowToPlayScreen()),
                                    ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFD700),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFFFFD700,
                                        ).withOpacity(0.35),
                                        blurRadius: 16,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'HOW TO PLAY',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.2,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 950.ms, duration: 450.ms)
                            .slideX(begin: -0.08, end: 0),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  AIDifficulty _levelToDifficulty(int level) {
    if (level <= 3) return AIDifficulty.easy;
    if (level <= 6) return AIDifficulty.medium;
    return AIDifficulty.hard;
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    int delay = 0,
  }) {
    return SizedBox(
          width: double.infinity,
          height: 56,
          child: GestureDetector(
            onTap: onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.7), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms)
        .slideX(begin: delay % 2 == 0 ? -0.08 : 0.08, end: 0);
  }

  void _showAIDifficultyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: Colors.amber.withOpacity(0.6),
                width: 1.5,
              ),
            ),
            title: const Text(
              'SELECT DIFFICULTY',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 16,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDifficultyTile(
                  'EASY',
                  AIDifficulty.easy,
                  Colors.greenAccent,
                  Icons.sentiment_satisfied_rounded,
                ),
                const Divider(color: Colors.white10),
                _buildDifficultyTile(
                  'MEDIUM',
                  AIDifficulty.medium,
                  Colors.orangeAccent,
                  Icons.sentiment_neutral_rounded,
                ),
                const Divider(color: Colors.white10),
                _buildDifficultyTile(
                  'HARD',
                  AIDifficulty.hard,
                  Colors.redAccent,
                  Icons.sentiment_very_dissatisfied_rounded,
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildDifficultyTile(
    String label,
    AIDifficulty diff,
    Color color,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Colors.white38,
      ),
      onTap: () {
        Navigator.pop(context);
        _navigateToGame(aiEnabled: true, difficulty: diff);
      },
    );
  }

  Widget _buildExitDialog() {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.amber.withOpacity(0.5), width: 1.5),
      ),
      title: const Text(
        "Exit Game?",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: const Text(
        "Are you sure you want to quit King's Rebellion?",
        style: TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('CANCEL', style: TextStyle(color: Colors.amber)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('EXIT'),
        ),
      ],
    );
  }

  PageRoute _pageRoute(Widget page) => MaterialPageRoute(builder: (_) => page);
}

// ─── Cinematic Board Painter ──────────────────────────────────────────────────

class _CinematicBoardPainter extends CustomPainter {
  final double progress;
  final Size size;

  const _CinematicBoardPainter({required this.progress, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final tileSize = canvasSize.width / 8;

    // Subtle animated shimmer angle
    final shimmerAngle = progress * 2 * math.pi;
    final shimmerX =
        canvasSize.width * 0.5 +
        canvasSize.width * 0.4 * math.cos(shimmerAngle);
    final shimmerY =
        canvasSize.height * 0.5 +
        canvasSize.height * 0.3 * math.sin(shimmerAngle);

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final isLight = (row + col) % 2 == 0;
        final rect = Rect.fromLTWH(
          col * tileSize,
          row * tileSize,
          tileSize,
          tileSize,
        );

        // Distance from shimmer source for highlight
        final cx = col * tileSize + tileSize / 2;
        final cy = row * tileSize + tileSize / 2;
        final dist = math.sqrt(
          (cx - shimmerX) * (cx - shimmerX) + (cy - shimmerY) * (cy - shimmerY),
        );
        final highlight =
            (1 - (dist / (canvasSize.width)).clamp(0.0, 1.0)) * 0.06;

        final base =
            isLight ? const Color(0xFF3A2E22) : const Color(0xFF1C1510);

        final paint =
            Paint()..color = Color.lerp(base, Colors.amber, highlight)!;

        canvas.drawRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBoardPainter old) =>
      old.progress != progress;
}
