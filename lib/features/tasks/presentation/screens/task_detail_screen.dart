import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/routing/app_router.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/core/utils/date_formatter.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';
import 'package:todo/features/tasks/presentation/widgets/delete_task_dialog.dart';
import 'package:todo/features/tasks/presentation/widgets/priority_chip.dart';
import 'package:todo/features/tasks/presentation/widgets/status_selector.dart';
import 'package:todo/shared/widgets/app_error_view.dart';
import 'package:todo/shared/widgets/app_loader.dart';

/// Displays complete details, timestamps, and edit/delete actions for a task.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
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
        ..showSnackBar(const SnackBar(content: Text('Task deleted.')));
      context.pop();
    } else {
      final error = ref.read(taskControllerProvider).error;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error != null
                  ? TaskController.readableError(error)
                  : 'Failed to delete task.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(sortedTasksProvider);

    return tasksAsync.when(
      loading: () => const Scaffold(body: AppLoader()),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: AppErrorView(
          message: TaskController.readableError(error),
          onRetry: () => ref.invalidate(tasksStreamProvider),
        ),
      ),
      data: (tasks) {
        final task = tasks.where((t) => t.id == taskId).firstOrNull;
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const AppErrorView(message: 'Task not found.'),
          );
        }

        final isOverdue = task.isOverdue();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Details'),
            actions: [
              IconButton(
                onPressed: () => context.push(AppRoutes.editTask, extra: task),
                tooltip: 'Edit task',
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () => _confirmDelete(context, ref, task),
                tooltip: 'Delete task',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spacingLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.title, style: AppTextStyles.screenHeading),
                          const SizedBox(height: AppConstants.spacingMd),
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingSm,
                            children: [
                              PriorityChip(priority: task.priority),
                              Chip(label: Text(task.status.label)),
                              if (isOverdue)
                                Chip(
                                  label: Text(
                                    'Overdue',
                                    style: AppTextStyles.metadata.copyWith(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor: AppColors.error.withValues(
                                    alpha: 0.12,
                                  ),
                                  side: BorderSide.none,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingLg),
                          const Text('Status', style: AppTextStyles.metadata),
                          const SizedBox(height: AppConstants.spacingSm),
                          StatusSelector(
                            selectedStatus: task.status,
                            enabled: !ref
                                .watch(taskControllerProvider)
                                .isLoading,
                            onChanged: (newStatus) async {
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
                          ),
                          const SizedBox(height: AppConstants.spacingLg),
                          const Text(
                            'Description',
                            style: AppTextStyles.metadata,
                          ),
                          const SizedBox(height: AppConstants.spacingXs),
                          Text(
                            task.description.isNotEmpty
                                ? task.description
                                : 'No description provided.',
                            style: AppTextStyles.body.copyWith(
                              color: task.description.isNotEmpty
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const Divider(height: AppConstants.spacingXl),
                          _DetailRow(
                            label: 'Due Date',
                            value: DateFormatter.formatDueDate(task.dueDate),
                            isHighlight: isOverdue,
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          _DetailRow(
                            label: 'Created',
                            value: DateFormatter.formatDateTime(task.createdAt),
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          _DetailRow(
                            label: 'Last Updated',
                            value: DateFormatter.formatDateTime(task.updatedAt),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.metadata),
        const SizedBox(width: AppConstants.spacingMd),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.body.copyWith(
              color: isHighlight ? AppColors.error : AppColors.textPrimary,
              fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
