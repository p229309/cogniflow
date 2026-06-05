// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/mental_state.dart';
import '../widgets/cognitive_load_bar.dart';
import '../widgets/mental_state_selector.dart';
import '../widgets/adaptive_task_card.dart';
import '../widgets/add_task_sheet.dart';
import '../theme/app_theme.dart';
import 'insights_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      final state = provider.mentalState;

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                state.backgroundGradientStart,
                state.backgroundGradientEnd,
              ],
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, provider),
                        const SizedBox(height: 24),
                        const MentalStateSelector(),
                        const SizedBox(height: 20),
                        const CognitiveLoadBar(),
                        const SizedBox(height: 28),
                        _buildTasksHeader(context, provider),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                provider.isLoading
                    ? const SliverFillRemaining(
                        child:
                            Center(child: CircularProgressIndicator()))
                    : provider.adaptedTasks.isEmpty
                        ? SliverFillRemaining(
                            child: _buildEmptyState(context, state))
                        : SliverPadding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (ctx, i) {
                                  final task = provider.adaptedTasks[i];
                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 10),
                                    child: AdaptiveTaskCard(
                                        task: task, index: i),
                                  );
                                },
                                childCount: provider.adaptedTasks.length,
                              ),
                            ),
                          ),
                if (provider.tasks.length >
                    provider.mentalState.maxVisibleTasks)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: _buildHiddenBanner(context, provider),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
        floatingActionButton: _buildFAB(context, state),
        bottomNavigationBar: _buildBottomNav(context),
      );
    });
  }

  Widget _buildHeader(BuildContext context, AppProvider provider) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                    ),
              ).animate().fadeIn(duration: 500.ms),
              const SizedBox(height: 2),
              Text(
                'CogniFlow',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      letterSpacing: -2,
                    ),
              ).animate().fadeIn(delay: 100.ms, duration: 500.ms),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: Text(
            provider.mentalState.emoji,
            style: const TextStyle(fontSize: 22),
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
      ],
    );
  }

  Widget _buildTasksHeader(BuildContext context, AppProvider provider) {
    final total =
        provider.tasks.where((t) => t.status.index != 2).length;
    final showing = provider.adaptedTasks.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'YOUR TASKS',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.textMuted,
                letterSpacing: 1.5,
              ),
        ),
        Text(
          showing == total ? '$total tasks' : 'Showing $showing of $total',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  Widget _buildHiddenBanner(BuildContext context, AppProvider provider) {
    final hidden = provider.tasks
            .where((t) => t.status.index != 2)
            .length -
        provider.mentalState.maxVisibleTasks;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.visibility_off_outlined,
              color: AppTheme.textMuted, size: 14),
          const SizedBox(width: 8),
          Text(
            '$hidden more tasks hidden · Switch to Energized to see all',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildEmptyState(BuildContext context, MentalState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('✨', style: const TextStyle(fontSize: 48))
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            Text(
              'Clear mind, clear path',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'No tasks yet. Tap + to add your first one.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, MentalState state) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => const AddTaskSheet(),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        // HCI: Fitts's Law — larger FAB when overwhelmed
        width: state == MentalState.overwhelmed ? 72 : 64,
        height: state == MentalState.overwhelmed ? 72 : 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              state.accentColor.withOpacity(0.8),
              state.accentColor,
            ],
          ),
          borderRadius: BorderRadius.circular(
              state == MentalState.overwhelmed ? 22 : 20),
          boxShadow: [
            BoxShadow(
              color: state.accentColor.withOpacity(0.35),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    ).animate().scale(
        delay: 300.ms, duration: 400.ms, curve: Curves.elasticOut);
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        border: const Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.home_rounded,
                      color: Color(0xFF93C5FD), size: 22),
                  const SizedBox(height: 2),
                  Text('Home',
                      style: TextStyle(
                          color: const Color(0xFF93C5FD),
                          fontSize: 10,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const InsightsScreen()),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.insights_rounded,
                      color: AppTheme.textMuted, size: 22),
                  const SizedBox(height: 2),
                  Text('Insights',
                      style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
