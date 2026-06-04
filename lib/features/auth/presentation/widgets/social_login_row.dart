import 'package:flutter/material.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';

/// Optional social login buttons row (Facebook, Google, Apple).
/// Currently informational only — wire up to OAuth providers as needed.
class SocialLoginRow extends StatelessWidget {
  final String label;

  const SocialLoginRow({
    super.key,
    this.label = 'or sign in with',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Divider with label
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.border)),
          ],
        ),

        const SizedBox(height: AppDimensions.base),

        // Social buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialButton(
              icon: Icons.facebook_rounded,
              color: const Color(0xFF1877F2),
              onTap: () {/* TODO: Facebook OAuth */},
            ),
            const SizedBox(width: AppDimensions.md),
            _SocialButton(
              icon: Icons.g_mobiledata_rounded,
              color: const Color(0xFFEA4335),
              onTap: () {/* TODO: Google OAuth */},
            ),
            const SizedBox(width: AppDimensions.md),
            _SocialButton(
              icon: Icons.apple_rounded,
              color: AppColors.textPrimary,
              onTap: () {/* TODO: Apple Sign In */},
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}
