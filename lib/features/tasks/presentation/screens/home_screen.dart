import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';
import 'package:gig_task_manager/core/router/app_router.dart';
import 'package:gig_task_manager/core/widgets/loading_overlay.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/presentation/providers/task_provider.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/filter_chip_row.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/task_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final filteredTasksAsync = ref.watch(filteredTasksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            _HomeHeader(userName: user?.firstName ?? 'there'),

            const SizedBox(height: AppDimensions.base),

            // Filter Chips
            const FilterChipRow(),

            const SizedBox(height: AppDimensions.sm),

            // Task List
            Expanded(
              child: filteredTasksAsync.when(
                data: (tasks) => _TaskList(tasks: tasks),
                loading: () => const AppLoadingIndicator(),
                error: (error, _) => AppEmptyState(
                  title: 'Failed to load tasks',
                  subtitle: error.toString(),
                  icon: Icons.error_outline_rounded,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.createTask),
        tooltip: 'Add Task',
        child: const Icon(Icons.add_rounded, size: 28),
      ).animate().scale(
            delay: 300.ms,
            duration: 400.ms,
            curve: Curves.elasticOut,
          ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _HomeHeader extends ConsumerStatefulWidget {
  final String userName;

  const _HomeHeader({required this.userName});

  @override
  ConsumerState<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<_HomeHeader> {
  bool _isSearching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        ref.read(taskSearchQueryProvider.notifier).state = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.xl,
        AppDimensions.xl,
        AppDimensions.xl,
        AppDimensions.base,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    Text(
                      'Hi, ${widget.userName}! 👋',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                    ),
                  ],
                ),
              ),
              // Search toggle button
              InkWell(
                onTap: _toggleSearch,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isSearching
                        ? AppColors.primaryContainer
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    _isSearching ? Icons.close_rounded : Icons.search_rounded,
                    color: _isSearching
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn().slideY(begin: -0.1, end: 0),

          // Search Field (animated)
          AnimatedCrossFade(
            firstChild: const SizedBox(height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: AppDimensions.md),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) {
                  ref.read(taskSearchQueryProvider.notifier).state = value;
                },
                decoration: InputDecoration(
                  hintText: 'Search tasks...',
                  hintStyle: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.base,
                    vertical: AppDimensions.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.inputRadius),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.inputRadius),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.inputRadius),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            crossFadeState: _isSearching
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ---------------------------------------------------------------------------
// Task List
// ---------------------------------------------------------------------------

class _TaskList extends ConsumerWidget {
  final List<TaskEntity> tasks;

  const _TaskList({required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      return AppEmptyState(
        title: 'No tasks found',
        subtitle: 'Tap the + button to create your first task.',
        icon: Icons.check_circle_outline_rounded,
        action: TextButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Task'),
          onPressed: () => context.push(AppRoutes.createTask),
        ),
      );
    }

    final today = DateTime.now();

    // Group tasks by section: Overdue, Today, Upcoming, No Date
    final overdue = tasks.where((t) => !t.completed && t.isOverdue).toList();
    final todayTasks = tasks.where((t) => t.isDueToday).toList();
    final upcoming = tasks
        .where(
          (t) => t.dueDate != null && !t.isDueToday && !t.isOverdue,
        )
        .toList();
    final noDueDate = tasks.where((t) => t.dueDate == null).toList();

    return ListView(
      padding: const EdgeInsets.only(
        left: AppDimensions.base,
        right: AppDimensions.base,
        bottom: 100,
      ),
      children: [
        if (overdue.isNotEmpty) ...[
          _SectionHeader(
            title: 'Overdue',
            count: overdue.length,
            color: AppColors.error,
          ),
          ...overdue.asMap().entries.map(
                (entry) => TaskCard(
                  task: entry.value,
                  animationDelay: entry.key * 50,
                ),
              ),
          const SizedBox(height: AppDimensions.base),
        ],
        if (todayTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Today', count: todayTasks.length),
          ...todayTasks.asMap().entries.map(
                (entry) => TaskCard(
                  task: entry.value,
                  animationDelay: entry.key * 50,
                ),
              ),
          const SizedBox(height: AppDimensions.base),
        ],
        if (upcoming.isNotEmpty) ...[
          _SectionHeader(title: 'Upcoming', count: upcoming.length),
          ...upcoming.asMap().entries.map(
                (entry) => TaskCard(
                  task: entry.value,
                  animationDelay: entry.key * 50,
                ),
              ),
          const SizedBox(height: AppDimensions.base),
        ],
        if (noDueDate.isNotEmpty) ...[
          _SectionHeader(title: 'No Due Date', count: noDueDate.length),
          ...noDueDate.asMap().entries.map(
                (entry) => TaskCard(
                  task: entry.value,
                  animationDelay: entry.key * 50,
                ),
              ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color? color;

  const _SectionHeader({
    required this.title,
    required this.count,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        bottom: AppDimensions.sm,
        top: AppDimensions.xs,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: color ?? AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(width: AppDimensions.xs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: (color ?? AppColors.textTertiary).withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color ?? AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
