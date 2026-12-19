import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';

/// Immutable state for combined priority and status task filtering.
class TaskFilterState {
  const TaskFilterState({this.selectedPriority, this.selectedStatus});

  final TaskPriority? selectedPriority;
  final TaskStatus? selectedStatus;

  bool get hasActiveFilters =>
      selectedPriority != null || selectedStatus != null;

  TaskFilterState copyWith({
    TaskPriority? selectedPriority,
    bool clearPriority = false,
    TaskStatus? selectedStatus,
    bool clearStatus = false,
  }) {
    return TaskFilterState(
      selectedPriority: clearPriority
          ? null
          : (selectedPriority ?? this.selectedPriority),
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
    );
  }
}

/// Manages local priority and status filter selections.
final taskFilterProvider =
    NotifierProvider.autoDispose<TaskFilterNotifier, TaskFilterState>(
      TaskFilterNotifier.new,
    );

class TaskFilterNotifier extends Notifier<TaskFilterState> {
  @override
  TaskFilterState build() {
    // Reset filters whenever the authenticated user changes.
    ref.watch(authStateProvider);
    return const TaskFilterState();
  }

  void setPriority(TaskPriority? priority) {
    state = state.copyWith(
      selectedPriority: priority,
      clearPriority: priority == null,
    );
  }

  void setStatus(TaskStatus? status) {
    state = state.copyWith(selectedStatus: status, clearStatus: status == null);
  }

  void clearFilters() {
    state = const TaskFilterState();
  }
}

/// Derives the filtered and sorted task list from [sortedTasksProvider]
/// without mutating Firestore or re-querying the database.
final filteredTasksProvider = Provider.autoDispose<AsyncValue<List<Task>>>((
  ref,
) {
  final sortedTasksAsync = ref.watch(sortedTasksProvider);
  final filter = ref.watch(taskFilterProvider);

  return sortedTasksAsync.whenData((tasks) {
    if (!filter.hasActiveFilters) {
      return tasks;
    }

    return tasks
        .where((task) {
          final matchesPriority =
              filter.selectedPriority == null ||
              task.priority == filter.selectedPriority;
          final matchesStatus =
              filter.selectedStatus == null ||
              task.status == filter.selectedStatus;
          return matchesPriority && matchesStatus;
        })
        .toList(growable: false);
  });
});
