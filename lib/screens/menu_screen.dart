
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_app/main.dart'; // For GameScreen (will move later if needed)
import 'package:flutter_app/services/audio_manager.dart';
import 'package:game_core/game_core.dart';
import 'package:flutter_app/screens/settings_screen.dart';

import 'package:flutter_app/services/game_storage.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _hasSavedGame = false;
  final GameStorage _storage = GameStorage();

  @override
  void initState() {
    super.initState();
    AudioManager().playMenuMusic();
    _checkSavedGame();
  }

  Future<void> _checkSavedGame() async {
    final hasSave = await _storage.hasSavedGame();
    if (mounted) {
      setState(() {
        _hasSavedGame = hasSave;
      });
    }
  }
  
  void _navigateToGame({bool loadSaved = false, bool aiEnabled = false, AIDifficulty? difficulty}) {
      AudioManager().stopMusic();
      Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(
          aiEnabled: aiEnabled, 
          aiDifficulty: difficulty,
          loadSaved: loadSaved,
        ),
      ),
    ).then((_) {
       AudioManager().playMenuMusic();
       _checkSavedGame(); // Refresh save state on return
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.grey[900],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.amber, width: 1.5),
            ),
            title: const Text(
              'Exit Royal Conquest?',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'Are you sure you want to exit?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('CANCEL', style: TextStyle(color: Colors.amber)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('EXIT'),
              ),
            ],
          ),
        );
        
        if (shouldExit == true && context.mounted) {
          // Exit app (on mobile this will minimize, on desktop it will close)
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black, Colors.grey[900]!],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Enhanced title with shimmer/gradient effect
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Colors.amber,
                      Colors.yellow[100]!,
                      Colors.amber,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(bounds),
                  child: const Text(
                    'ROYAL CONQUEST',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4,
                      fontFamily: 'Serif',
                      shadows: [
                        Shadow(color: Colors.amber, blurRadius: 20, offset: Offset(0, 0)),
                        Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(2, 2)),
                      ],
                    ),
                  ),
                ).animate(onPlay: (controller) => controller.repeat())
                  .fadeIn(duration: 800.ms)
                  .slideY(begin: -0.2, end: 0)
                  .shimmer(duration: 2000.ms, delay: 1000.ms),
                
                const SizedBox(height: 10),
                const Text(
                  'A New Era of Chess Begins',
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: Colors.amberAccent,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 2),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 50),

                if (_hasSavedGame)
                  _buildMenuButton(context, 'RESUME GAME', () {
                     _navigateToGame(loadSaved: true);
                  }).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0).scale(delay: 600.ms),
                
                if (_hasSavedGame) const SizedBox(height: 20),
                
                _buildMenuButton(context, 'PLAY VS AI', () {
                  _showAIDifficultyDialog(context);
                }).animate().fadeIn(delay: 700.ms).slideX(begin: -0.2, end: 0).scale(delay: 700.ms),
                
                const SizedBox(height: 20),
                
                _buildMenuButton(context, '2 PLAYER LOCAL', () {
                   _navigateToGame(aiEnabled: false);
                }).animate().fadeIn(delay: 900.ms).slideX(begin: 0.2, end: 0).scale(delay: 900.ms),

                const SizedBox(height: 20),

                _buildMenuButton(context, 'SETTINGS', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                  );
                }).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.2, end: 0).scale(delay: 1100.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String text, VoidCallback onPressed) {
    return Container(
      width: 250,
      height: 60,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black87,
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.amber, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  void _showAIDifficultyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.amber, width: 1)),
        title: const Text('Select Difficulty', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDifficultyTile(context, 'Easy', AIDifficulty.easy),
            _buildDifficultyTile(context, 'Medium', AIDifficulty.medium),
            _buildDifficultyTile(context, 'Hard', AIDifficulty.hard),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDifficultyTile(BuildContext context, String title, AIDifficulty difficulty) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.amber),
      onTap: () {
        Navigator.pop(context);
        _navigateToGame(aiEnabled: true, difficulty: difficulty);
      },
    );
  }
}
