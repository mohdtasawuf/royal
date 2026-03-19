import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/services/audio_manager.dart';
import 'package:flutter_app/services/game_storage.dart';
import 'package:game_core/game_core.dart';

class CareerSelectionScreen extends StatefulWidget {
  const CareerSelectionScreen({super.key});

  @override
  State<CareerSelectionScreen> createState() => _CareerSelectionScreenState();
}

class _CareerSelectionScreenState extends State<CareerSelectionScreen> {
  final GameStorage _storage = GameStorage();

  // Career progress
  int _unlockedLevel = 1;
  int _totalPoints = 0;
  int _wins = 0;
  int _losses = 0;
  int _goldMedals = 0;
  int _silverMedals = 0;
  Map<int, String> _levelMedals = {};

  // Career session
  int? _resumeLevel;
  bool _hasCareerSession = false;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = await _storage.getCareerProgress();
    final hasSession = await GameStorage.instance.hasSavedGame();

    if (mounted) {
      setState(() {
        _unlockedLevel = progress['level'] as int? ?? 1;
        _totalPoints = progress['points'] as int? ?? 0;
        _wins = progress['wins'] as int? ?? 0;
        _losses = progress['losses'] as int? ?? 0;
        _goldMedals = progress['goldMedals'] as int? ?? 0;
        _silverMedals = progress['silverMedals'] as int? ?? 0;
        _levelMedals = (progress['levelMedals'] as Map<int, String>?) ?? {};

        if (hasSession) {
          // Fallback to highest unlocked level for resume banner context 
          // (since level isn't natively embedded in atomic GameState JSON)
          _resumeLevel = _unlockedLevel;
          _hasCareerSession = true;
        } else {
          _resumeLevel = null;
          _hasCareerSession = false;
        }
        _isLoading = false;
      });
    }
  }

  String _getRankTitle() {
    if (_unlockedLevel > 10) return '♛ Emperor';
    if (_unlockedLevel >= 8) return '⚔ Grand Warlord';
    if (_unlockedLevel >= 5) return '🛡 Knight Commander';
    if (_unlockedLevel >= 3) return '⚡ Veteran Squire';
    return '🗡 Aspiring Squire';
  }

  AIDifficulty _getLevelDifficulty(int level) {
    if (level <= 3) return AIDifficulty.easy;
    if (level <= 7) return AIDifficulty.medium;
    return AIDifficulty.hard;
  }

  Color _difficultyColor(AIDifficulty d) {
    switch (d) {
      case AIDifficulty.easy: return Colors.greenAccent;
      case AIDifficulty.medium: return Colors.orangeAccent;
      case AIDifficulty.hard: return Colors.redAccent;
    }
  }

  String _difficultyLabel(AIDifficulty d) {
    switch (d) {
      case AIDifficulty.easy: return 'EASY';
      case AIDifficulty.medium: return 'MEDIUM';
      case AIDifficulty.hard: return 'HARD';
    }
  }

  Future<void> _launchLevel(int level) async {
    if (level > _unlockedLevel) return;
    await AudioManager().stopMusic();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          aiEnabled: true,
          aiDifficulty: _getLevelDifficulty(level),
          isCareerMode: true,
          careerLevel: level,
          currentPoints: _totalPoints,
        ),
      ),
    );
    if (!mounted) return;
    AudioManager().playMenuMusic();
    _loadProgress();
  }

  Future<void> _resumeCareer() async {
    final hasSave = await GameStorage.instance.hasSavedGame();
    if (!hasSave || !mounted) return;
    
    // We infer the level from current progression since the atomic save 
    // stripped out legacy multi-key career properties.
    final level = _unlockedLevel;
    final points = _totalPoints;
    
    await AudioManager().stopMusic();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          aiEnabled: true,
          aiDifficulty: _getLevelDifficulty(level),
          isCareerMode: true,
          careerLevel: level,
          currentPoints: points,
          loadSaved: true,
        ),
      ),
    );
    if (!mounted) return;
    AudioManager().playMenuMusic();
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'CAREER MODE',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              const Color(0xFF1A0A2E).withOpacity(0.8),
              Colors.black,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // ── Stats header ────────────────────────────────────────
              _buildStatsHeader().animate().fadeIn(duration: 500.ms),

              const SizedBox(height: 12),

              // ── Resume session banner ────────────────────────────────
              if (_hasCareerSession && _resumeLevel != null)
                _buildResumeBanner()
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: -0.1, end: 0),

              if (_hasCareerSession) const SizedBox(height: 12),

              // ── Level list ─────────────────────────────────────────
              Expanded(
                child: ListView.separated(
                  itemCount: 10,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final level = index + 1;
                    return _buildLevelCard(level)
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 100 * index), duration: 350.ms)
                        .slideX(begin: index % 2 == 0 ? -0.05 : 0.05, end: 0);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.amber.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Text(
            _getRankTitle(),
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statChip(Icons.star_rounded, '$_totalPoints', 'POINTS', Colors.amber),
              _statChip(Icons.emoji_events_rounded, '$_wins', 'WINS', Colors.greenAccent),
              _statChip(Icons.close_rounded, '$_losses', 'LOSSES', Colors.redAccent),
              _statChip(Icons.workspace_premium_rounded, '$_goldMedals', 'GOLD', const Color(0xFFFFD700)),
              _statChip(Icons.military_tech_rounded, '$_silverMedals', 'SILVER', const Color(0xFFC0C0C0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(
                color: Colors.white38, fontSize: 9, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildResumeBanner() {
    return GestureDetector(
      onTap: _resumeCareer,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.15),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.play_circle_fill_rounded,
                color: Colors.greenAccent, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RESUME SAVED GAME',
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Continue Level $_resumeLevel',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white38, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(int level) {
    final isLocked = level > _unlockedLevel;
    final diff = _getLevelDifficulty(level);
    final diffColor = _difficultyColor(diff);
    final medal = _levelMedals[level];
    final isCompleted = level < _unlockedLevel;
    final isCurrent = level == _unlockedLevel;

    return GestureDetector(
      onTap: isLocked ? null : () => _launchLevel(level),
      child: Opacity(
        opacity: isLocked ? 0.45 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isLocked
                ? const Color(0xFF111111)
                : isCurrent
                    ? diffColor.withOpacity(0.06)
                    : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isLocked
                  ? Colors.white12
                  : isCurrent
                      ? diffColor.withOpacity(0.6)
                      : diffColor.withOpacity(0.25),
              width: isCurrent ? 1.5 : 1,
            ),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: diffColor.withOpacity(0.12),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Level number badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLocked
                      ? Colors.white10
                      : diffColor.withOpacity(0.15),
                  border: Border.all(
                    color: isLocked ? Colors.white12 : diffColor.withOpacity(0.5),
                  ),
                ),
                child: Center(
                  child: isLocked
                      ? const Icon(Icons.lock_rounded,
                          color: Colors.white30, size: 18)
                      : Text(
                          '$level',
                          style: TextStyle(
                            color: diffColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Level $level',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (level == 10) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: Colors.red.withOpacity(0.5)),
                            ),
                            child: const Text('FINAL BOSS',
                                style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _difficultyLabel(diff),
                      style: TextStyle(
                        color: diffColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Medal
              if (medal != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Icon(
                    medal == 'gold'
                        ? Icons.workspace_premium_rounded
                        : Icons.military_tech_rounded,
                    color: medal == 'gold'
                        ? const Color(0xFFFFD700)
                        : const Color(0xFFC0C0C0),
                    size: 28,
                  ),
                ),

              // Action
              if (!isLocked)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: diffColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: diffColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    isCompleted || medal != null ? 'REPLAY' : 'PLAY',
                    style: TextStyle(
                      color: diffColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
