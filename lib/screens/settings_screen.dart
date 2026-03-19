
import 'package:flutter/material.dart';
import 'package:flutter_app/services/audio_manager.dart';
import 'package:flutter_app/services/theme_controller.dart';
import 'package:flutter_app/components/board_visuals.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('SETTINGS', style: TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AUDIO',
              style: TextStyle(
                color: Colors.amber,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildToggle(
              'Music',
              !AudioManager().isMusicMuted,
              (val) {
                setState(() {
                  AudioManager().toggleMusic();
                });
              },
            ),
            const SizedBox(height: 16),
            _buildToggle(
              'Sound Effects',
              !AudioManager().isSfxMuted,
              (val) {
                setState(() {
                  AudioManager().toggleSfx();
                });
              },
            ),
            const SizedBox(height: 32),
            const Text(
              'APPEARANCE',
              style: TextStyle(
                color: Colors.amber,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildThemeSelector(),
            const SizedBox(height: 24),
            _buildPieceStyleSelector(),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                'Royal Conquest v1.0.0',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Game Theme',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildThemeOption(GameTheme.standard),
                const SizedBox(width: 12),
                _buildThemeOption(GameTheme.royal),
                const SizedBox(width: 12),
                _buildThemeOption(GameTheme.neon),
                const SizedBox(width: 12),
                _buildThemeOption(GameTheme.icy),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieceStyleSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chess Pieces',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: PieceStyle.values.map(_buildPieceStyleOption).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPieceStyleOption(PieceStyle style) {
    final currentStyle = ThemeController().currentPieceStyle;
    final isSelected = currentStyle == style;
    final accent = _pieceStyleAccent(style);

    return GestureDetector(
      onTap: () {
        setState(() {
          ThemeController().setPieceStyle(style);
        });
      },
      child: Container(
        width: 138,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? accent : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: accent.withOpacity(0.35), blurRadius: 10)]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _pieceStyleLabel(style),
              style: TextStyle(
                color: isSelected ? accent : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _pieceStyleTagline(style),
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 11,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _pieceStyleLabel(PieceStyle style) {
    switch (style) {
      case PieceStyle.standard:
        return 'Classic';
      case PieceStyle.wooden:
        return 'Wooden';
      case PieceStyle.modern:
        return 'Modern';
      case PieceStyle.glass:
        return 'Glass';
      case PieceStyle.royal:
        return 'Royal';
      case PieceStyle.neon:
        return 'Neon';
      case PieceStyle.icy:
        return 'Frozen';
    }
  }

  String _pieceStyleTagline(PieceStyle style) {
    switch (style) {
      case PieceStyle.standard:
        return 'Traditional tournament look';
      case PieceStyle.wooden:
        return 'Warm carved wood finish';
      case PieceStyle.modern:
        return 'Minimal clean silhouette';
      case PieceStyle.glass:
        return 'Cold translucent crystal feel';
      case PieceStyle.royal:
        return 'Gold-heavy ceremonial set';
      case PieceStyle.neon:
        return 'Arcade glow edges';
      case PieceStyle.icy:
        return 'Frosted blue battle set';
    }
  }

  Color _pieceStyleAccent(PieceStyle style) {
    switch (style) {
      case PieceStyle.standard:
        return Colors.amber;
      case PieceStyle.wooden:
        return const Color(0xFFD9A066);
      case PieceStyle.modern:
        return Colors.blueGrey.shade200;
      case PieceStyle.glass:
        return Colors.cyanAccent;
      case PieceStyle.royal:
        return const Color(0xFFFFD700);
      case PieceStyle.neon:
        return Colors.cyanAccent;
      case PieceStyle.icy:
        return Colors.lightBlueAccent;
    }
  }

  Widget _buildThemeOption(GameTheme theme) {
    // Watch the controller for changes
    final currentTheme = ThemeController().currentTheme;
    final isSelected = currentTheme.name == theme.name;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          ThemeController().setTheme(theme);
        });
      },
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? Colors.amber : Colors.white24, 
                width: isSelected ? 3 : 1.5
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: theme.accent.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ] : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  // Board colors
                  Row(
                    children: [
                      Expanded(child: Container(color: theme.boardLight)),
                      Expanded(child: Container(color: theme.boardDark)),
                    ],
                  ),
                  // Diagonal cut for variation or just simple
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            theme.name,
            style: TextStyle(
              color: isSelected ? theme.accent : Colors.white70, 
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(String title, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.amber,
          ),
        ],
      ),
    );
  }
}
