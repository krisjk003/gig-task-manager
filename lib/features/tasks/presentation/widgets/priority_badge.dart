import 'package:flutter/material.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';

/// Compact colored badge displaying a task's priority level.
class PriorityBadge extends StatelessWidget {
  final Priority priority;

  /// When true, renders a larger pill with icon + label.
  final bool expanded;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.expanded = false,
  });

  Color get _bgColor {
    switch (priority) {
      case Priority.high:
        return AppColors.priorityHighBg;
      case Priority.medium:
        return AppColors.priorityMediumBg;
      case Priority.low:
        return AppColors.priorityLowBg;
    }
  }

  Color get _textColor {
    switch (priority) {
      case Priority.high:
        return AppColors.priorityHigh;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.low:
        return AppColors.priorityLow;
    }
  }

  IconData get _icon {
    switch (priority) {
      case Priority.high:
        return Icons.keyboard_double_arrow_up_rounded;
      case Priority.medium:
        return Icons.drag_handle_rounded;
      case Priority.low:
        return Icons.keyboard_double_arrow_down_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (expanded) {
      return _ExpandedBadge(
        label: priority.label,
        icon: _icon,
        bgColor: _bgColor,
        textColor: _textColor,
      );
    }
    return _CompactBadge(
      label: priority.label,
      bgColor: _bgColor,
      textColor: _textColor,
    );
  }
}

class _CompactBadge extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _CompactBadge({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _ExpandedBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color textColor;

  const _ExpandedBadge({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Priority selector widget used in task form.
class PrioritySelector extends StatelessWidget {
  final Priority selected;
  final ValueChanged<Priority> onChanged;

  const PrioritySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: Priority.values.map((p) {
        final isSelected = p == selected;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onChanged(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? _bgColor(p) : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? _textColor(p) : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _icon(p),
                      size: 18,
                      color:
                          isSelected ? _textColor(p) : AppColors.textTertiary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            isSelected ? _textColor(p) : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _bgColor(Priority p) {
    switch (p) {
      case Priority.high:
        return AppColors.priorityHighBg;
      case Priority.medium:
        return AppColors.priorityMediumBg;
      case Priority.low:
        return AppColors.priorityLowBg;
    }
  }

  Color _textColor(Priority p) {
    switch (p) {
      case Priority.high:
        return AppColors.priorityHigh;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.low:
        return AppColors.priorityLow;
    }
  }

  IconData _icon(Priority p) {
    switch (p) {
      case Priority.high:
        return Icons.keyboard_double_arrow_up_rounded;
      case Priority.medium:
        return Icons.drag_handle_rounded;
      case Priority.low:
        return Icons.keyboard_double_arrow_down_rounded;
    }
  }
}
