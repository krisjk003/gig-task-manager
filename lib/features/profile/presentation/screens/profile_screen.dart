import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gig_task_manager/core/constants/app_colors.dart';
import 'package:gig_task_manager/core/constants/app_dimensions.dart';
import 'package:gig_task_manager/core/router/app_router.dart';
import 'package:gig_task_manager/core/utils/snackbar_utils.dart';
import 'package:gig_task_manager/core/utils/validators.dart';
import 'package:gig_task_manager/core/widgets/app_button.dart';
import 'package:gig_task_manager/core/widgets/loading_overlay.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/profile/presentation/providers/profile_provider.dart';
import 'package:gig_task_manager/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:gig_task_manager/features/profile/presentation/widgets/settings_tile.dart';
import 'package:gig_task_manager/features/tasks/presentation/providers/task_provider.dart';

/// Profile screen with user info, stats, and account settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(profileProvider);
    final tasksAsync = ref.watch(tasksStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) => _ProfileContent(
            displayName: profile?.displayName ?? user?.displayName ?? 'User',
            email: profile?.email ?? user?.email ?? '',
            initials: profile?.initials ??
                (user?.displayName.isNotEmpty == true
                    ? user!.displayName[0].toUpperCase()
                    : 'U'),
            bio: profile?.bio,
            tasksAsync: tasksAsync,
          ),
          loading: () => const AppLoadingIndicator(),
          error: (_, __) => _ProfileContent(
            displayName: user?.displayName ?? 'User',
            email: user?.email ?? '',
            initials: user?.displayName.isNotEmpty == true
                ? user!.displayName[0].toUpperCase()
                : 'U',
            bio: null,
            tasksAsync: tasksAsync,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile Content
// ---------------------------------------------------------------------------

class _ProfileContent extends ConsumerWidget {
  final String displayName;
  final String email;
  final String initials;
  final String? bio;
  final AsyncValue tasksAsync;

  const _ProfileContent({
    required this.displayName,
    required this.email,
    required this.initials,
    required this.bio,
    required this.tasksAsync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header
        _ProfileHeader(
          displayName: displayName,
          email: email,
          initials: initials,
          bio: bio,
        ).animate().fadeIn().slideY(begin: -0.05, end: 0),

        const SizedBox(height: AppDimensions.base),

        // Stats Card
        _StatsCard(tasksAsync: tasksAsync)
            .animate(delay: 100.ms)
            .fadeIn()
            .slideY(begin: 0.05, end: 0),

        const SizedBox(height: AppDimensions.base),

        // Account Settings Section
        const SettingsSectionHeader(title: 'Account'),
        _AccountSettingsGroup(
          displayName: displayName,
          email: email,
        ).animate(delay: 150.ms).fadeIn(),

        const SizedBox(height: AppDimensions.base),

        // App Section
        const SettingsSectionHeader(title: 'App'),
        _AppSettingsGroup().animate(delay: 200.ms).fadeIn(),

        const SizedBox(height: AppDimensions.base),

        // Danger Zone
        const SettingsSectionHeader(title: 'Account Actions'),
        _DangerZone().animate(delay: 250.ms).fadeIn(),

        const SizedBox(height: 80),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Profile Header
// ---------------------------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String email;
  final String initials;
  final String? bio;

  const _ProfileHeader({
    required this.displayName,
    required this.email,
    required this.initials,
    required this.bio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.xl,
        AppDimensions.xl,
        AppDimensions.xl,
        AppDimensions.xxl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Avatar
          ProfileAvatar(
            initials: initials,
            size: 88,
          ),

          const SizedBox(height: AppDimensions.base),

          // Name
          Text(
            displayName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 4),

          // Email
          Text(
            email,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),

          if (bio != null && bio!.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.sm),
            Text(
              bio!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats Card
// ---------------------------------------------------------------------------

class _StatsCard extends StatelessWidget {
  final AsyncValue tasksAsync;

  const _StatsCard({required this.tasksAsync});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.base),
      padding: const EdgeInsets.all(AppDimensions.base),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: tasksAsync.when(
        data: (tasks) {
          final taskList = tasks as List;
          final total = taskList.length;
          final completed =
              taskList.where((t) => (t as dynamic).completed == true).length;
          final pending = total - completed;

          return Row(
            children: [
              _StatItem(
                value: '$total',
                label: 'Total',
                color: AppColors.primary,
              ),
              _StatDivider(),
              _StatItem(
                value: '$completed',
                label: 'Completed',
                color: AppColors.success,
              ),
              _StatDivider(),
              _StatItem(
                value: '$pending',
                label: 'Pending',
                color: AppColors.warning,
              ),
            ],
          );
        },
        loading: () => const SizedBox(
          height: 60,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.border,
    );
  }
}

// ---------------------------------------------------------------------------
// Settings Groups
// ---------------------------------------------------------------------------

class _AccountSettingsGroup extends ConsumerWidget {
  final String displayName;
  final String email;

  const _AccountSettingsGroup({
    required this.displayName,
    required this.email,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.base),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.person_outline_rounded,
            label: 'Display Name',
            value: displayName,
            onTap: () => _showEditNameDialog(context, ref, displayName),
          ),
          SettingsTile(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: email,
            showDivider: false,
            onTap: null, // Email cannot be changed via this screen
            trailing: const Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(
      BuildContext context, WidgetRef ref, String currentName) {
    showDialog(
      context: context,
      builder: (ctx) => _EditNameDialog(currentName: currentName),
    );
  }
}

class _EditNameDialog extends ConsumerStatefulWidget {
  final String currentName;

  const _EditNameDialog({required this.currentName});

  @override
  ConsumerState<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends ConsumerState<_EditNameDialog> {
  late final TextEditingController _controller;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty || name == widget.currentName) {
      Navigator.of(context).pop();
      return;
    }

    final error = Validators.fullName(name);
    if (error != null) {
      SnackBarUtils.showError(context, error);
      return;
    }

    setState(() => _isLoading = true);
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final updateError = await ref
        .read(profileNotifierProvider.notifier)
        .updateDisplayName(uid: user.uid, displayName: name);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (updateError != null) {
      SnackBarUtils.showError(context, updateError);
    } else {
      Navigator.of(context).pop();
      SnackBarUtils.showSuccess(context, 'Name updated successfully!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      ),
      title: const Text('Edit Display Name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'Enter your name',
          prefixIcon: Icon(Icons.person_outline_rounded),
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}

class _AppSettingsGroup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.base),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            iconColor: AppColors.info,
            iconBgColor: AppColors.infoBg,
            onTap: () {
              SnackBarUtils.showInfo(
                  context, 'Notifications settings coming soon.');
            },
          ),
          SettingsTile(
            icon: Icons.info_outline_rounded,
            label: 'About',
            value: 'Version 1.0.0',
            iconColor: AppColors.textSecondary,
            iconBgColor: AppColors.surfaceVariant,
            showDivider: false,
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Gig Task Manager',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 Gig Task Manager',
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DangerZone extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.base),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SettingsTile(
        icon: Icons.logout_rounded,
        label: 'Sign Out',
        isDestructive: true,
        showDivider: false,
        onTap: () => _confirmSignOut(context, ref),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        ),
        title: const Text('Sign Out?'),
        content: const Text(
          'You will be returned to the login screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              final error =
                  await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                if (error != null) {
                  SnackBarUtils.showError(context, error);
                } else {
                  context.go(AppRoutes.login);
                }
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
