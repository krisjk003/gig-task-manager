import 'package:flutter/material.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';

/// Reusable settings list tile with icon, label, optional value, and tap action.
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Color? iconColor;
  final Color? iconBgColor;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showDivider;
  final bool isDestructive;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.iconColor,
    this.iconBgColor,
    this.onTap,
    this.trailing,
    this.showDivider = true,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor =
        iconColor ?? (isDestructive ? AppColors.error : AppColors.primary);
    final effectiveIconBg = iconBgColor ??
        (isDestructive ? AppColors.errorBg : AppColors.primaryContainer);
    final effectiveLabelColor =
        isDestructive ? AppColors.error : AppColors.textPrimary;

    return Column(
      children: [
        Material(
          color: AppColors.surface,
          child: InkWell(
            onTap: onTap,
            splashColor: effectiveIconColor.withValues(alpha: 0.06),
            highlightColor: effectiveIconColor.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.base,
                vertical: AppDimensions.md,
              ),
              child: Row(
                children: [
                  // Icon container
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: effectiveIconBg,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: effectiveIconColor,
                    ),
                  ),

                  const SizedBox(width: AppDimensions.md),

                  // Label & Value
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: effectiveLabelColor,
                          ),
                        ),
                        if (value != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            value!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Trailing widget or default chevron
                  trailing ??
                      (onTap != null
                          ? const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textTertiary,
                              size: 18,
                            )
                          : const SizedBox.shrink()),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          const Padding(
            padding: EdgeInsets.only(left: 64),
            child: Divider(height: 1, color: AppColors.divider),
          ),
      ],
    );
  }
}

/// Section header for grouping settings tiles.
class SettingsSectionHeader extends StatelessWidget {
  final String title;

  const SettingsSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.base,
        AppDimensions.base,
        AppDimensions.base,
        AppDimensions.xs,
      ),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textTertiary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
