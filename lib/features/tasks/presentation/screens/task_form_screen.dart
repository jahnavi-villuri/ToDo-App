import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/core/utils/date_formatter.dart';
import 'package:todo/core/utils/validators.dart';
import 'package:todo/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';
import 'package:todo/features/tasks/presentation/widgets/status_selector.dart';
import 'package:todo/shared/widgets/app_button.dart';

/// Form screen for creating a new task or editing an existing task.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.initialTask});

  final Task? initialTask;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _dueDate;
  late TaskPriority _priority;
  late TaskStatus _status;
  String? _dueDateError;

  bool get _isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _dueDate = task?.dueDate;
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.pending;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = _dueDate ?? today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(today) ? today : initialDate,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5),
    );

    if (picked != null && mounted) {
      setState(() {
        // Set end-of-day so tasks due today are not marked overdue at midnight.
        _dueDate = DateTime(picked.year, picked.month, picked.day, 23, 59);
        _dueDateError = null;
      });
    }
  }

  Future<void> _submit() async {
    ref.read(taskControllerProvider.notifier).clearError();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasDueDate = _dueDate != null;

    if (!hasDueDate) {
      setState(() {
        _dueDateError = 'Please select a due date.';
      });
    }

    if (!isFormValid || !hasDueDate) {
      return;
    }

    FocusScope.of(context).unfocus();
    final controller = ref.read(taskControllerProvider.notifier);
    final success = _isEditing
        ? await controller.updateTask(
            existingTask: widget.initialTask!,
            title: _titleController.text,
            description: _descriptionController.text,
            dueDate: _dueDate!,
            priority: _priority,
            status: _status,
          )
        : await controller.createTask(
            title: _titleController.text,
            description: _descriptionController.text,
            dueDate: _dueDate!,
            priority: _priority,
            status: _status,
          );

    if (success && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Task updated successfully.'
                  : 'Task created successfully.',
            ),
          ),
        );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskControllerProvider);
    final isLoading = taskState.isLoading;
    final errorMessage = taskState.hasError
        ? TaskController.readableError(taskState.error!)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Task' : 'New Task')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (errorMessage != null) ...[
                      AuthErrorBanner(message: errorMessage),
                      const SizedBox(height: AppConstants.spacingLg),
                    ],
                    TextFormField(
                      controller: _titleController,
                      enabled: !isLoading,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateTaskTitle,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g., Deliver client package',
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !isLoading,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                        hintText: 'Add notes, address, or instructions',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    const Text('Due Date', style: AppTextStyles.metadata),
                    const SizedBox(height: AppConstants.spacingXs),
                    InkWell(
                      onTap: isLoading ? null : _pickDueDate,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMd,
                      ),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          errorText: _dueDateError,
                          prefixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        child: Text(
                          _dueDate != null
                              ? DateFormatter.formatDueDate(_dueDate!)
                              : 'Select due date',
                          style: _dueDate != null
                              ? AppTextStyles.body
                              : AppTextStyles.metadata,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    const Text('Priority', style: AppTextStyles.metadata),
                    const SizedBox(height: AppConstants.spacingSm),
                    Wrap(
                      spacing: AppConstants.spacingSm,
                      runSpacing: AppConstants.spacingSm,
                      children: TaskPriority.values.map((priority) {
                        final selected = _priority == priority;
                        return ChoiceChip(
                          label: Text(priority.label),
                          selected: selected,
                          onSelected: isLoading
                              ? null
                              : (_) => setState(() => _priority = priority),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    const Text('Status', style: AppTextStyles.metadata),
                    const SizedBox(height: AppConstants.spacingSm),
                    StatusSelector(
                      selectedStatus: _status,
                      enabled: !isLoading,
                      onChanged: (status) => setState(() => _status = status),
                    ),
                    const SizedBox(height: AppConstants.spacingXl),
                    AppButton(
                      label: _isEditing ? 'Update Task' : 'Save Task',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    OutlinedButton(
                      onPressed: isLoading ? null : () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMd,
                          ),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
