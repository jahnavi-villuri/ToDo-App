import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_filter_provider.dart';

/// Combined priority and status filter bar for the task dashboard.
class TaskFilterBar extends ConsumerWidget {
  const TaskFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Filters', style: AppTextStyles.metadata),
            const Spacer(),
            if (filter.hasActiveFilters)
              TextButton(
                onPressed: notifier.clearFilters,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingSm,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Clear'),
              ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingXs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipItem(
                label: 'All Priorities',
                selected: filter.selectedPriority == null,
                onSelected: () => notifier.setPriority(null),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskPriority.high.label,
                selected: filter.selectedPriority == TaskPriority.high,
                onSelected: () => notifier.setPriority(TaskPriority.high),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskPriority.medium.label,
                selected: filter.selectedPriority == TaskPriority.medium,
                onSelected: () => notifier.setPriority(TaskPriority.medium),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskPriority.low.label,
                selected: filter.selectedPriority == TaskPriority.low,
                onSelected: () => notifier.setPriority(TaskPriority.low),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipItem(
                label: 'All Statuses',
                selected: filter.selectedStatus == null,
                onSelected: () => notifier.setStatus(null),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskStatus.pending.label,
                selected: filter.selectedStatus == TaskStatus.pending,
                onSelected: () => notifier.setStatus(TaskStatus.pending),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskStatus.notCompleted.label,
                selected: filter.selectedStatus == TaskStatus.notCompleted,
                onSelected: () => notifier.setStatus(TaskStatus.notCompleted),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              _FilterChipItem(
                label: TaskStatus.completed.label,
                selected: filter.selectedStatus == TaskStatus.completed,
                onSelected: () => notifier.setStatus(TaskStatus.completed),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: AppTextStyles.metadata.copyWith(
          color: selected ? AppColors.onPrimary : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedColor: AppColors.primary,
      onSelected: (_) => onSelected(),
    );
  }
}
