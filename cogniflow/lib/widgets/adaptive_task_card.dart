// lib/widgets/adaptive_task_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../models/mental_state.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class AdaptiveTaskCard extends StatefulWidget {
  final Task task;
  final int index;

  const AdaptiveTaskCard({super.key, required this.task, required this.index});

  @override
  State<AdaptiveTaskCard> createState() => _AdaptiveTaskCardState();
}

class _AdaptiveTaskCardState extends State<AdaptiveTaskCard> {
  bool _isHovered = false;
  bool _isCompleting = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      final state = provider.mentalState;
      final task = widget.task;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        constraints: BoxConstraints(minHeight: state.taskCardHeight),
        child: Dismissible(
          key: Key(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFF87171).withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_outline,
                color: Color(0xFFF87171), size: 22),
          ),
          onDismissed: (_) {
            HapticFeedback.mediumImpact();
            provider.deleteTask(task.id);
          },
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: () => _showTaskDetail(context, task, provider),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: _isHovered
                      ? AppTheme.surfaceCard
                      : AppTheme.surfaceCard.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isHovered
                        ? task.weightColor.withOpacity(0.4)
                        : AppTheme.border,
                  ),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: task.weightColor.withOpacity(0.08),
                            blurRadius: 16,
                            spreadRadius: 0,
                          )
                        ]
                      : null,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // HCI: large tap target for completion checkbox
                      GestureDetector(
                        onTap: () => _completeTask(provider, task),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: task.weightColor.withOpacity(0.6),
                              width: 1.5,
                            ),
                            color: _isCompleting
                                ? task.weightColor.withOpacity(0.3)
                                : Colors.transparent,
                          ),
                          child: _isCompleting
                              ? Icon(Icons.check,
                                  color: task.weightColor, size: 14)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Left accent line
                      Container(
                        width: 3,
                        height: state.taskCardHeight * 0.5,
                        decoration: BoxDecoration(
                          color: task.weightColor.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              task.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: state ==
                                            MentalState.overwhelmed
                                        ? 15
                                        : 14,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            // Progressive disclosure: show description only when appropriate
                            if (state.showDescription &&
                                task.description != null &&
                                task.description!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                task.description!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (state.showTags && task.tags.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: task.tags
                                    .take(2)
                                    .map((tag) => Container(
                                          margin:
                                              const EdgeInsets.only(right: 4),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: AppTheme.border,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            tag,
                                            style: const TextStyle(
                                              color: AppTheme.textMuted,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Weight badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: task.weightColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: task.weightColor.withOpacity(0.25)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(task.weightIcon,
                                color: task.weightColor, size: 12),
                            if (state != MentalState.focused) ...[
                              const SizedBox(width: 4),
                              Text(
                                task.weightLabel,
                                style: TextStyle(
                                  color: task.weightColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      )
          .animate(delay: (widget.index * 60).ms)
          .fadeIn(duration: 400.ms)
          .slideX(begin: 0.05, end: 0);
    });
  }

  void _completeTask(AppProvider provider, Task task) {
    HapticFeedback.mediumImpact();
    setState(() => _isCompleting = true);
    Future.delayed(const Duration(milliseconds: 400), () {
      provider.completeTask(task.id);
    });
  }

  void _showTaskDetail(
      BuildContext context, Task task, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskDetailSheet(task: task, provider: provider),
    );
  }
}

class _TaskDetailSheet extends StatefulWidget {
  final Task task;
  final AppProvider provider;
  const _TaskDetailSheet({required this.task, required this.provider});

  @override
  State<_TaskDetailSheet> createState() => _TaskDetailSheetState();
}

class _TaskDetailSheetState extends State<_TaskDetailSheet> {
  late CognitiveWeight _weight;

  @override
  void initState() {
    super.initState();
    _weight = widget.task.weight;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.task.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close,
                    color: AppTheme.textMuted, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          if (widget.task.description != null &&
              widget.task.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(widget.task.description!,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 20),
          Text(
            'COGNITIVE WEIGHT',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textMuted,
                  letterSpacing: 1.5,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: CognitiveWeight.values.map((w) {
              final isSelected = _weight == w;
              final temp = Task(
                  id: '',
                  title: '',
                  weight: w,
                  createdAt: DateTime.now());
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _weight = w);
                    widget.provider.updateTask(
                        widget.task.copyWith(weight: w));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? temp.weightColor.withOpacity(0.2)
                          : AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? temp.weightColor.withOpacity(0.6)
                            : AppTheme.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(temp.weightIcon,
                            color: temp.weightColor, size: 18),
                        const SizedBox(height: 4),
                        Text(
                          temp.weightLabel,
                          style: TextStyle(
                            color: temp.weightColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                widget.provider.completeTask(widget.task.id);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6EE7B7).withOpacity(0.2),
                foregroundColor: const Color(0xFF6EE7B7),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(
                      color: Color(0xFF6EE7B7), width: 0.5),
                ),
              ),
              child: const Text('Mark Complete',
                  style:
                      TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
