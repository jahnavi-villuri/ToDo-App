import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';

/// Authenticated landing screen displaying the user greeting and logout action.
/// Task CRUD, filtering, and statistics will be added in Phases 4-8.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).asData?.value;
    final authControllerState = ref.watch(authControllerProvider);
    final isLoggingOut = authControllerState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            onPressed: isLoggingOut
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            tooltip: 'Sign out',
            icon: isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${user?.displayName ?? 'there'}',
                        style: AppTextStyles.screenHeading,
                      ),
                      if (user != null && user.email.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.spacingXs),
                        Text(user.email, style: AppTextStyles.metadata),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.task_alt_rounded,
                        size: 56,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      const Text(
                        'You are signed in',
                        style: AppTextStyles.sectionHeading,
                      ),
                      const SizedBox(height: AppConstants.spacingXs),
                      const Text(
                        'Task management will be connected in the next phase.',
                        style: AppTextStyles.metadata,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
