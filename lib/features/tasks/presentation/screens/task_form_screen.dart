import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';
import 'package:gig_task_manager/core/utils/date_utils.dart';
import 'package:gig_task_manager/core/utils/snackbar_utils.dart';
import 'package:gig_task_manager/core/utils/validators.dart';
import 'package:gig_task_manager/core/widgets/app_button.dart';
import 'package:gig_task_manager/core/widgets/app_text_field.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/presentation/providers/task_provider.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/priority_badge.dart';

/// Screen for creating a new task or editing an existing one.
class TaskFormScreen extends ConsumerStatefulWidget {
  /// If null, we are creating a new task. If provided, editing.
  final TaskEntity? task;

  const TaskFormScreen({super.key, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late Priority _selectedPriority;
  DateTime? _selectedDueDate;
  bool _isLoading = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      _selectedPriority = widget.task!.priority;
      _selectedDueDate = widget.task!.dueDate;
    } else {
      _selectedPriority = Priority.medium;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);
    if (user == null) {
      SnackBarUtils.showError(context, 'You must be logged in to save tasks.');
      return;
    }

    setState(() => _isLoading = true);

    String? error;

    if (_isEditing) {
      final updatedTask = widget.task!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        dueDate: _selectedDueDate,
        clearDueDate: _selectedDueDate == null,
        updatedAt: DateTime.now(),
      );
      error =
          await ref.read(taskNotifierProvider.notifier).updateTask(updatedTask);
    } else {
      error = await ref.read(taskNotifierProvider.notifier).createTask(
            userId: user.uid,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueDate: _selectedDueDate,
            priority: _selectedPriority,
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      SnackBarUtils.showError(context, error);
    } else {
      SnackBarUtils.showSuccess(
        context,
        _isEditing
            ? 'Task updated successfully!'
            : 'Task created successfully!',
      );
      context.pop();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  void _clearDate() {
    setState(() => _selectedDueDate = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.xl),
          children: [
            // Title Field
            AppTextField(
              label: 'Task Title',
              hint: 'What needs to be done?',
              controller: _titleController,
              prefixIcon: Icons.title_rounded,
              validator: Validators.taskTitle,
              textInputAction: TextInputAction.next,
              maxLength: 100,
            ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: AppDimensions.base),

            // Description Field
            AppTextField(
              label: 'Description',
              hint: 'Add more details (optional)',
              controller: _descriptionController,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              prefixIcon: Icons.notes_rounded,
              textInputAction: TextInputAction.newline,
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: AppDimensions.xl),

            // Due Date Picker
            _buildSectionLabel('Due Date'),
            const SizedBox(height: AppDimensions.xs),
            _DueDatePicker(
              selectedDate: _selectedDueDate,
              onPickDate: _pickDate,
              onClearDate: _clearDate,
            ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: AppDimensions.xl),

            // Priority Selector
            _buildSectionLabel('Priority'),
            const SizedBox(height: AppDimensions.sm),
            PrioritySelector(
              selected: _selectedPriority,
              onChanged: (p) => setState(() => _selectedPriority = p),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: AppDimensions.xxxl),

            // Save Button
            AppButton(
              label: _isEditing ? 'Update Task' : 'Create Task',
              onPressed: _save,
              isLoading: _isLoading,
              icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
            ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.2, end: 0),

            const SizedBox(height: AppDimensions.xl),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.close_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
        onPressed: () => context.pop(),
      ),
      title: Text(
        _isEditing ? 'Edit Task' : 'New Task',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        if (_isEditing)
          Padding(
            padding: const EdgeInsets.only(right: AppDimensions.base),
            child: IconButton(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
              ),
              onPressed: _confirmDelete,
            ),
          ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.2,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('This action cannot be undone.'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        ),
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

    if (confirmed != true || !mounted) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    final error = await ref.read(taskNotifierProvider.notifier).deleteTask(
          userId: user.uid,
          taskId: widget.task!.id,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      SnackBarUtils.showError(context, error);
    } else {
      SnackBarUtils.showSuccess(context, 'Task deleted.');
      context.pop();
    }
  }
}

// ---------------------------------------------------------------------------
// Due Date Picker Widget
// ---------------------------------------------------------------------------

class _DueDatePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final VoidCallback onPickDate;
  final VoidCallback onClearDate;

  const _DueDatePicker({
    required this.selectedDate,
    required this.onPickDate,
    required this.onClearDate,
  });

  @override
  Widget build(BuildContext context) {
    final hasDate = selectedDate != null;
    final label = hasDate
        ? AppDateUtils.formatDueDate(selectedDate)
        : 'Select a due date';

    return GestureDetector(
      onTap: onPickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.base,
          vertical: AppDimensions.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
          border: Border.all(
            color: hasDate ? AppColors.primary : AppColors.border,
            width: hasDate ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: hasDate ? AppColors.primary : AppColors.textTertiary,
            ),
            const SizedBox(width: AppDimensions.sm),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: hasDate ? FontWeight.w500 : FontWeight.w400,
                  color:
                      hasDate ? AppColors.textPrimary : AppColors.textTertiary,
                ),
              ),
            ),
            if (hasDate)
              GestureDetector(
                onTap: onClearDate,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            if (!hasDate)
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
