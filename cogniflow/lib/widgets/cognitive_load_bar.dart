// lib/widgets/cognitive_load_bar.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/task.dart';
import '../models/mental_state.dart';
import '../theme/app_theme.dart';

class CognitiveLoadBar extends StatelessWidget {
  const CognitiveLoadBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      final load = provider.totalCognitiveLoad;
      final state = provider.mentalState;

      Color barColor;
      String loadLabel;
      if (load < 0.35) {
        barColor = const Color(0xFF6EE7B7);
        loadLabel = 'Low load';
      } else if (load < 0.65) {
        barColor = const Color(0xFF93C5FD);
        loadLabel = 'Moderate';
      } else if (load < 0.85) {
        barColor = const Color(0xFFFBBF24);
        loadLabel = 'High load';
      } else {
        barColor = const Color(0xFFF9A8D4);
        loadLabel = 'Critical';
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cognitive Load',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.textSecondary,
                        letterSpacing: 1,
                        fontSize: 11,
                      ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: barColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: barColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    loadLabel,
                    style: TextStyle(
                      color: barColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    height: 8,
                    width: MediaQuery.of(context).size.width * load * 0.75,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [barColor.withOpacity(0.6), barColor],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _WeightDot(
                    color: const Color(0xFF6EE7B7),
                    label: 'Light',
                    count: provider.weightBreakdown[CognitiveWeight.light] ?? 0),
                const SizedBox(width: 12),
                _WeightDot(
                    color: const Color(0xFF93C5FD),
                    label: 'Medium',
                    count:
                        provider.weightBreakdown[CognitiveWeight.medium] ?? 0),
                const SizedBox(width: 12),
                _WeightDot(
                    color: const Color(0xFFF9A8D4),
                    label: 'Heavy',
                    count: provider.weightBreakdown[CognitiveWeight.heavy] ?? 0),
                const Spacer(),
                Text(
                  '${provider.completedTasks.length} done today',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
    });
  }
}

class _WeightDot extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  const _WeightDot(
      {required this.color, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          '$count $label',
          style: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
