import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/routing/app_router.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';
import 'package:todo/features/tasks/presentation/widgets/delete_task_dialog.dart';
import 'package:todo/features/tasks/presentation/widgets/empty_task_view.dart';
import 'package:todo/features/tasks/presentation/widgets/task_card.dart';
import 'package:todo/features/tasks/presentation/widgets/task_filter_bar.dart';
import 'package:todo/shared/widgets/app_error_view.dart';
import 'package:todo/shared/widgets/app_loader.dart';

/// Main authenticated dashboard displaying task counts and sorted tasks.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).asData?.value;
    final authControllerState = ref.watch(authControllerProvider);
    final isLoggingOut = authControllerState.isLoading;
    final allTasksAsync = ref.watch(sortedTasksProvider);
    final filteredTasksAsync = ref.watch(filteredTasksProvider);
    final filterState = ref.watch(taskFilterProvider);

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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createTask),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingLg,
                    AppConstants.spacingSm,
                    AppConstants.spacingLg,
                    AppConstants.spacingMd,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user?.displayName ?? 'there'}',
                          style: AppTextStyles.screenHeading,
                        ),
                        const SizedBox(height: AppConstants.spacingMd),
                        allTasksAsync.maybeWhen(
                          data: (tasks) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TaskSummaryBar(tasks: tasks),
                              if (tasks.isNotEmpty) ...[
                                const SizedBox(height: AppConstants.spacingMd),
                                const TaskFilterBar(),
                              ],
                            ],
                          ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
                ...filteredTasksAsync.when(
                  loading: () => const [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppLoader(),
                    ),
                  ],
                  error: (error, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppErrorView(
                        message: TaskController.readableError(error),
                        onRetry: () => ref.invalidate(tasksStreamProvider),
                      ),
                    ),
                  ],
                  data: (tasks) {
                    if (tasks.isEmpty) {
                      if (filterState.hasActiveFilters) {
                        return [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyFilteredView(
                              onClearFilters: () => ref
                                  .read(taskFilterProvider.notifier)
                                  .clearFilters(),
                            ),
                          ),
                        ];
                      }
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyTaskView(
                            onCreateTask: () =>
                                context.push(AppRoutes.createTask),
                          ),
                        ),
                      ];
                    }
                    return [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppConstants.spacingLg,
                          AppConstants.spacingXs,
                          AppConstants.spacingLg,
                          88,
                        ),
                        sliver: SliverList.separated(
                          itemCount: tasks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppConstants.spacingMd),
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return TaskCard(
                              task: task,
                              onTap: () => context.push(
                                AppRoutes.taskDetailPath(task.id),
                              ),
                              onEdit: () =>
                                  context.push(AppRoutes.editTask, extra: task),
                              onStatusChanged: (newStatus) async {
                                final success = await ref
                                    .read(taskControllerProvider.notifier)
                                    .updateTaskStatus(
                                      task: task,
                                      status: newStatus,
                                    );
                                if (!success && context.mounted) {
                                  final error = ref
                                      .read(taskControllerProvider)
                                      .error;
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          error != null
                                              ? TaskController.readableError(
                                                  error,
                                                )
                                              : 'Failed to update status.',
                                        ),
                                      ),
                                    );
                                }
                              },
                              onDelete: () async {
                                final confirmed = await showDeleteTaskDialog(
                                  context,
                                  taskTitle: task.title,
                                );
                                if (!confirmed || !context.mounted) return;
                                final success = await ref
                                    .read(taskControllerProvider.notifier)
                                    .deleteTask(task.id);
                                if (!context.mounted) return;
                                if (success) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text('Task deleted.'),
                                      ),
                                    );
                                } else {
                                  final error = ref
                                      .read(taskControllerProvider)
                                      .error;
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          error != null
                                              ? TaskController.readableError(
                                                  error,
                                                )
                                              : 'Failed to delete task.',
                                        ),
                                      ),
                                    );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskSummaryBar extends StatelessWidget {
  const _TaskSummaryBar({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final pending = tasks.where((t) => t.status == TaskStatus.pending).length;
    final notCompleted = tasks
        .where((t) => t.status == TaskStatus.notCompleted)
        .length;
    final completed = tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;

    return Wrap(
      spacing: AppConstants.spacingSm,
      runSpacing: AppConstants.spacingSm,
      children: [
        _StatChip(label: 'Total', count: total, color: AppColors.primary),
        _StatChip(
          label: 'Pending',
          count: pending,
          color: AppColors.textSecondary,
        ),
        _StatChip(
          label: 'Not Completed',
          count: notCompleted,
          color: AppColors.priorityMedium,
        ),
        _StatChip(
          label: 'Completed',
          count: completed,
          color: AppColors.priorityLow,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingMd,
        vertical: AppConstants.spacingXs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '$label: $count',
        style: AppTextStyles.metadata.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyFilteredView extends StatelessWidget {
  const _EmptyFilteredView({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.filter_list_off_rounded,
              size: 48,
              color: AppColors.secondary,
            ),
            const SizedBox(height: AppConstants.spacingMd),
            const Text(
              'No matching tasks',
              style: AppTextStyles.sectionHeading,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXs),
            const Text(
              'Try clearing or changing your priority and status filters.',
              style: AppTextStyles.metadata,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingLg),
            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
