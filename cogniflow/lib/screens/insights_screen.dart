// lib/screens/insights_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/task.dart';
import '../models/mental_state.dart';
import '../theme/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      final breakdown = provider.weightBreakdown;
      final total = breakdown.values.fold(0, (a, b) => a + b);
      final completed = provider.completedTasks.length;

      return Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: AppTheme.textSecondary, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Insights',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel(context, 'WORKLOAD DISTRIBUTION'),
              const SizedBox(height: 14),
              _buildPieChart(context, breakdown, total),
              const SizedBox(height: 24),
              _buildSectionLabel(context, 'SUMMARY'),
              const SizedBox(height: 14),
              _buildStatGrid(context, provider, total, completed),
              const SizedBox(height: 24),
              _buildSectionLabel(context, 'HCI ADAPTATION LOG'),
              const SizedBox(height: 14),
              _buildAdaptationLog(context, provider),
              const SizedBox(height: 24),
              _buildSectionLabel(context, 'COMPLETED TASKS'),
              const SizedBox(height: 14),
              ...provider.completedTasks.isEmpty
                  ? [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('No completed tasks yet.',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ),
                      )
                    ]
                  : provider.completedTasks
                      .take(10)
                      .map((t) => _buildCompletedItem(context, t))
                      .toList(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppTheme.textMuted,
            letterSpacing: 1.5,
          ),
    );
  }

  Widget _buildPieChart(BuildContext context,
      Map<CognitiveWeight, int> breakdown, int total) {
    if (total == 0) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Center(
          child: Text('No active tasks',
              style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 36,
                sections: [
                  if ((breakdown[CognitiveWeight.light] ?? 0) > 0)
                    PieChartSectionData(
                      value:
                          (breakdown[CognitiveWeight.light] ?? 0).toDouble(),
                      color: const Color(0xFF6EE7B7),
                      radius: 28,
                      title: '',
                    ),
                  if ((breakdown[CognitiveWeight.medium] ?? 0) > 0)
                    PieChartSectionData(
                      value:
                          (breakdown[CognitiveWeight.medium] ?? 0).toDouble(),
                      color: const Color(0xFF93C5FD),
                      radius: 28,
                      title: '',
                    ),
                  if ((breakdown[CognitiveWeight.heavy] ?? 0) > 0)
                    PieChartSectionData(
                      value:
                          (breakdown[CognitiveWeight.heavy] ?? 0).toDouble(),
                      color: const Color(0xFFF9A8D4),
                      radius: 28,
                      title: '',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: CognitiveWeight.values.map((w) {
                final task = Task(
                    id: '', title: '', weight: w, createdAt: DateTime.now());
                final count = breakdown[w] ?? 0;
                final pct = total > 0 ? (count / total * 100).round() : 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: task.weightColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        task.weightLabel,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$count ($pct%)',
                        style: TextStyle(
                          color: task.weightColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatGrid(BuildContext context, AppProvider provider,
      int total, int completed) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _StatCard(
          label: 'Active Tasks',
          value: '$total',
          color: const Color(0xFF93C5FD),
          icon: Icons.pending_actions,
        ),
        _StatCard(
          label: 'Completed',
          value: '$completed',
          color: const Color(0xFF6EE7B7),
          icon: Icons.check_circle_outline,
        ),
        _StatCard(
          label: 'Cognitive Load',
          value: '${(provider.totalCognitiveLoad * 100).round()}%',
          color: const Color(0xFFFBBF24),
          icon: Icons.psychology_outlined,
        ),
        _StatCard(
          label: 'Mode',
          value: provider.mentalState.emoji,
          label2: provider.mentalState.label,
          color: provider.mentalState.accentColor,
          icon: Icons.auto_awesome,
        ),
      ],
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms);
  }

  Widget _buildAdaptationLog(BuildContext context, AppProvider provider) {
    final state = provider.mentalState;
    final adaptations = [
      _AdaptationEntry(
        icon: Icons.visibility,
        label: 'Task visibility',
        value: '${state.maxVisibleTasks} tasks shown',
        description: 'Reduces overwhelm via progressive disclosure',
      ),
      _AdaptationEntry(
        icon: Icons.open_in_full,
        label: 'Card size',
        value: '${state.taskCardHeight.round()}px height',
        description: 'Larger targets = easier to tap (Fitts\'s Law)',
      ),
      _AdaptationEntry(
        icon: Icons.article_outlined,
        label: 'Description',
        value: state.showDescription ? 'Visible' : 'Hidden',
        description: 'Reduces info density when cognitively loaded',
      ),
      _AdaptationEntry(
        icon: Icons.label_outline,
        label: 'Tags',
        value: state.showTags ? 'Visible' : 'Hidden',
        description: 'Secondary info shown only when capacity allows',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: adaptations.asMap().entries.map((entry) {
          final a = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: state.accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(a.icon,
                          color: state.accentColor, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(a.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 13)),
                              Text(a.value,
                                  style: TextStyle(
                                    color: state.accentColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(a.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.key < adaptations.length - 1)
                const Divider(
                    height: 1, color: AppTheme.border, indent: 16),
            ],
          );
        }).toList(),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 500.ms);
  }

  Widget _buildCompletedItem(BuildContext context, Task task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded,
              color: const Color(0xFF6EE7B7).withOpacity(0.6), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textMuted,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 13,
                  ),
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: task.weightColor.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? label2;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.label2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: color.withOpacity(0.6), size: 14),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          if (label2 != null)
            Text(label2!,
                style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11)),
        ],
      ),
    );
  }
}

class _AdaptationEntry {
  final IconData icon;
  final String label;
  final String value;
  final String description;
  _AdaptationEntry({
    required this.icon,
    required this.label,
    required this.value,
    required this.description,
  });
}
