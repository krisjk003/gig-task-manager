import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';
import 'package:gig_task_manager/core/router/app_router.dart';
import 'package:gig_task_manager/core/utils/date_utils.dart';
import 'package:gig_task_manager/core/utils/snackbar_utils.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/presentation/providers/task_provider.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/priority_badge.dart';

/// Card widget displaying a single task.
class TaskCard extends ConsumerWidget {
  final TaskEntity task;
  final int animationDelay;

  const TaskCard({
    super.key,
    required this.task,
    this.animationDelay = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: _DismissBackground(),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) async {
        if (user == null) return;
        final error = await ref.read(taskNotifierProvider.notifier).deleteTask(
              userId: user.uid,
              taskId: task.id,
            );
        if (context.mounted && error != null) {
          SnackBarUtils.showError(context, error);
        } else if (context.mounted) {
          SnackBarUtils.showSuccess(context, 'Task deleted.');
        }
      },
      child: _CardContent(task: task)
          .animate(delay: Duration(milliseconds: animationDelay))
          .fadeIn(duration: 300.ms)
          .slideY(begin: 0.1, end: 0, duration: 300.ms),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _CardContent extends ConsumerWidget {
  final TaskEntity task;

  const _CardContent({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.editTask, extra: task),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.sm),
        decoration: BoxDecoration(
          color: task.completed
              ? AppColors.surface.withOpacity(0.7)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: task.isOverdue
                ? AppColors.error.withOpacity(0.3)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.base),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Completion Checkbox
              Padding(
                padding: const EdgeInsets.only(top: 2, right: AppDimensions.sm),
                child: GestureDetector(
                  onTap: () async {
                    if (user == null) return;
                    await ref
                        .read(taskNotifierProvider.notifier)
                        .toggleCompletion(
                          userId: user.uid,
                          taskId: task.id,
                          completed: !task.completed,
                        );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: task.completed
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: task.completed
                            ? AppColors.primary
                            : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: task.completed
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ),

              // Task Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Priority Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: task.completed
                                  ? AppColors.textTertiary
                                  : AppColors.textPrimary,
                              decoration: task.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: AppColors.textTertiary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.xs),
                        PriorityBadge(priority: task.priority),
                      ],
                    ),

                    // Description
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: task.completed
                              ? AppColors.textTertiary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],

                    const SizedBox(height: AppDimensions.sm),

                    // Due Date
                    _DueDateChip(task: task),
                  ],
                ),
              ),

              // Chevron
              const Padding(
                padding: EdgeInsets.only(top: 2, left: AppDimensions.xs),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textTertiary,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueDateChip extends StatelessWidget {
  final TaskEntity task;

  const _DueDateChip({required this.task});

  @override
  Widget build(BuildContext context) {
    if (task.dueDate == null) return const SizedBox.shrink();

    final isOverdue = task.isOverdue;
    final label = AppDateUtils.formatDueDate(task.dueDate);

    final color = isOverdue
        ? AppColors.error
        : task.isDueToday
            ? AppColors.primary
            : AppColors.textSecondary;
    final bgColor = isOverdue
        ? AppColors.priorityHighBg
        : task.isDueToday
            ? AppColors.primaryContainer
            : AppColors.surfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue
                ? Icons.warning_amber_rounded
                : Icons.calendar_today_rounded,
            size: 11,
            color: color,
          ),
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

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.sm),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppDimensions.xl),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      ),
      child: const Icon(
        Icons.delete_outline_rounded,
        color: AppColors.error,
        size: 24,
      ),
    );
  }
}
