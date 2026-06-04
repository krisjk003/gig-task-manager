import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/presentation/providers/task_provider.dart';

/// Displays a summary banner with task completion stats.
class TaskStatsBanner extends ConsumerWidget {
  const TaskStatsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider);

    return tasksAsync.when(
      data: (tasks) => _StatsBannerContent(tasks: tasks),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _StatsBannerContent extends StatelessWidget {
  final List<TaskEntity> tasks;

  const _StatsBannerContent({required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    final total = tasks.length;
    final completed = tasks.where((t) => t.completed).length;
    final overdue = tasks.where((t) => t.isOverdue).length;
    final highPriority =
        tasks.where((t) => t.priority == Priority.high && !t.completed).length;

    final completionRate = total > 0 ? completed / total : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.base,
        vertical: AppDimensions.xs,
      ),
      padding: const EdgeInsets.all(AppDimensions.base),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed of $total tasks done',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(completionRate * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.sm),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            child: LinearProgressIndicator(
              value: completionRate,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),

          const SizedBox(height: AppDimensions.md),

          // Stats row
          Row(
            children: [
              if (overdue > 0)
                _StatChip(
                  icon: Icons.warning_amber_rounded,
                  label: '$overdue overdue',
                  color: Colors.white.withValues(alpha: 0.9),
                  bgColor: Colors.red.withValues(alpha: 0.3),
                ),
              if (overdue > 0 && highPriority > 0)
                const SizedBox(width: AppDimensions.xs),
              if (highPriority > 0)
                _StatChip(
                  icon: Icons.keyboard_double_arrow_up_rounded,
                  label: '$highPriority high priority',
                  color: Colors.white.withValues(alpha: 0.9),
                  bgColor: Colors.white.withValues(alpha: 0.2),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
