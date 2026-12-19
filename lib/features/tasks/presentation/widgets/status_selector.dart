import 'package:flutter/material.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';

/// Shared selector for switching between Pending, Not Completed, and Completed.
class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
    this.enabled = true,
  });

  final TaskStatus selectedStatus;
  final ValueChanged<TaskStatus> onChanged;
  final bool enabled;

  static Color colorFor(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return AppColors.textSecondary;
      case TaskStatus.notCompleted:
        return AppColors.priorityMedium;
      case TaskStatus.completed:
        return AppColors.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacingSm,
      runSpacing: AppConstants.spacingSm,
      children: TaskStatus.values.map((status) {
        final isSelected = selectedStatus == status;
        final color = colorFor(status);
        return ChoiceChip(
          label: Text(
            status.label,
            style: AppTextStyles.metadata.copyWith(
              color: isSelected ? AppColors.onPrimary : color,
              fontWeight: FontWeight.w600,
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primary,
          onSelected: enabled ? (_) => onChanged(status) : null,
        );
      }).toList(),
    );
  }
}
