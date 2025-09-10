import 'package:flutter/material.dart';

class ScoreBoard extends StatelessWidget {
  final Map<String, int> scores;
  final String current;
  const ScoreBoard({super.key, required this.scores, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildScoreCard('X', scores['X'] ?? 0),
        _buildCenterCard(),
        _buildScoreCard('O', scores['O'] ?? 0),
      ],
    );
  }

  Widget _buildScoreCard(String player, int score) {
    return Column(
      children: [
        Text(player, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(score.toString(), style: const TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget _buildCenterCard() {
    return Column(
      children: [
        const Text('Draws', style: TextStyle(fontSize: 14)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text('${scores['D'] ?? 0}', style: const TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}
