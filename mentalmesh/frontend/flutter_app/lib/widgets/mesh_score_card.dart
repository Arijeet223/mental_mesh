import 'package:flutter/material.dart';

// TODO: Add Hero tag 'mesh-score-card' for transition to MeshScreen
// TODO: Animate score changes with TweenAnimationBuilder
// TODO: Color-code arc by score range (green/yellow/red)

class MeshScoreCard extends StatelessWidget {
  final double score; // 0 - 100

  const MeshScoreCard({super.key, required this.score});

  Color _scoreColor() {
    if (score >= 70) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String _scoreLabel() {
    if (score >= 70) return 'Thriving';
    if (score >= 40) return 'Fair';
    return 'Needs Attention';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Circular score indicator — TODO: replace with animated arc painter
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(_scoreColor()),
                  ),
                  Text(
                    score.toStringAsFixed(0),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _scoreColor(),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mesh Score',
                    style: Theme.of(context).textTheme.labelMedium),
                Text(
                  _scoreLabel(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text('Updated just now',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
