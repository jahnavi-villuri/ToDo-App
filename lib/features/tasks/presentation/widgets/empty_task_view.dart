import 'package:flutter/material.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';

/// Empty state displayed when the user has no tasks yet.
class EmptyTaskView extends StatelessWidget {
  const EmptyTaskView({
    super.key,
    required this.onCreateTask,
  });

  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.assignment_outlined,
              size: 56,
              color: AppColors.secondary,
            ),
            const SizedBox(height: AppConstants.spacingMd),
            const Text(
              'No tasks yet',
              style: AppTextStyles.sectionHeading,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXs),
            const Text(
              'Add your first assignment or deadline to stay organized.',
              style: AppTextStyles.metadata,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingLg),
            ElevatedButton.icon(
              onPressed: onCreateTask,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }
}
