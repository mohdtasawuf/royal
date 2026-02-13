
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_app/services/audio_manager.dart';

class PauseMenu extends StatefulWidget {
  final VoidCallback onResume;
  final VoidCallback onQuit;
  final VoidCallback onSaveAndQuit;

  const PauseMenu({
    super.key,
    required this.onResume,
    required this.onQuit,
    required this.onSaveAndQuit,
  });

  @override
  State<PauseMenu> createState() => _PauseMenuState();
}

class _PauseMenuState extends State<PauseMenu> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 20,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'PAUSED',
                  style: TextStyle(
                    color: Colors.white, 
                    fontSize: 32, 
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 30),
                _buildButton(context, 'RESUME', widget.onResume, isPrimary: true),
                const SizedBox(height: 16),
                _buildButton(context, 'SAVE & QUIT', widget.onSaveAndQuit),
                const SizedBox(height: 16),
                _buildToggleRow('Music', !AudioManager().isMusicMuted, () {
                  setState(() {
                    AudioManager().toggleMusic();
                  });
                }),
                const SizedBox(height: 12),
                _buildToggleRow('Sound', !AudioManager().isSfxMuted, () {
                  setState(() {
                    AudioManager().toggleSfx();
                  });
                }),
                const SizedBox(height: 24),
                _buildButton(context, 'RESIGN', widget.onQuit, isDestructive: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String text, VoidCallback onPressed, {bool isPrimary = false, bool isDestructive = false}) {
    Color bgColor = isPrimary ? Colors.amber[800]! : Colors.white10;
    Color textColor = Colors.white;
    if (isDestructive) {
      bgColor = Colors.red.withOpacity(0.8);
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
    );
  }

  Widget _buildToggleRow(String title, bool value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            Icon(
              value ? Icons.check_circle : Icons.circle_outlined,
              color: value ? Colors.amber : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
