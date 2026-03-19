import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F16),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
        title: const Text(
          'How To Play',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "KING'S REBELLION - HOW TO PLAY",
              style: TextStyle(
                color: Color(0xFFFFD54F),
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            SizedBox(height: 22),
            _SectionTitle('THE REBEL KING'),
            _SectionBody([
              'The King moves as a Queen + Knight.',
              'The King can be captured.',
              'If your King is captured -> you lose immediately.',
            ]),
            SizedBox(height: 16),
            _SectionTitle('KING ENERGY'),
            _SectionBody([
              'Each King starts with 20 Energy.',
              'Extended moves cost 1 Energy.',
              'Normal 1-square moves cost 0 Energy.',
              'Capturing restores 2 Energy.',
              'When Energy reaches 0 -> King becomes normal permanently.',
            ]),
            SizedBox(height: 16),
            _SectionTitle('VICTORY'),
            _SectionBody([
              'Capture the enemy King.',
              'Trap opponent with no legal moves.',
              'Capture all opponent pieces.',
            ]),
            SizedBox(height: 16),
            _SectionTitle('DRAW'),
            _SectionBody([
              'Same board repeated 3 times.',
              '50 moves without capture or pawn movement.',
            ]),
            SizedBox(height: 16),
            _SectionTitle('STRATEGY'),
            _SectionBody([
              'Use your King aggressively.',
              'Manage Energy wisely.',
              'Avoid repetition loops.',
            ]),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFFFB300),
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _SectionBody extends StatelessWidget {
  final List<String> points;
  const _SectionBody(this.points);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            points
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '- $line',
                      style: const TextStyle(
                        color: Color(0xFFE5E7EB),
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}
