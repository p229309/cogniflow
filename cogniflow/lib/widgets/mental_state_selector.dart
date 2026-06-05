// lib/widgets/mental_state_selector.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/mental_state.dart';
import '../theme/app_theme.dart';

class MentalStateSelector extends StatelessWidget {
  const MentalStateSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              'HOW ARE YOU FEELING?',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textMuted,
                    letterSpacing: 1.5,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: MentalState.values.asMap().entries.map((entry) {
              final state = entry.value;
              final isSelected = provider.mentalState == state;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    provider.setMentalState(state);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    margin: EdgeInsets.only(
                        right: entry.key < MentalState.values.length - 1
                            ? 8
                            : 0),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? state.accentColor.withOpacity(0.18)
                          : AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? state.accentColor.withOpacity(0.6)
                            : AppTheme.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.emoji,
                          style: TextStyle(
                            fontSize: isSelected ? 24 : 20,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? state.accentColor
                                : AppTheme.textMuted,
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .animate(target: isSelected ? 1 : 0)
                    .scale(begin: const Offset(1, 1), end: const Offset(1.03, 1.03), duration: 200.ms),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(provider.mentalState),
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: provider.mentalState.accentColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: provider.mentalState.accentColor,
                    size: 13,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.mentalState.hint,
                      style: TextStyle(
                        color: provider.mentalState.accentColor
                            .withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}
