import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/core/providers/firebase_providers.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:todo/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';
import 'package:todo/features/tasks/domain/usecases/add_task.dart';
import 'package:todo/features/tasks/domain/usecases/delete_task.dart';
import 'package:todo/features/tasks/domain/usecases/get_tasks.dart';
import 'package:todo/features/tasks/domain/usecases/update_task.dart';
import 'package:todo/features/tasks/domain/usecases/update_task_status.dart';

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>((ref) {
  return TaskRemoteDataSource(firestore: ref.watch(firebaseFirestoreProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskRemoteDataSourceProvider));
});

final getTasksUseCaseProvider = Provider<GetTasks>((ref) {
  return GetTasks(ref.watch(taskRepositoryProvider));
});

final addTaskUseCaseProvider = Provider<AddTask>((ref) {
  return AddTask(ref.watch(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider<UpdateTask>((ref) {
  return UpdateTask(ref.watch(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider<DeleteTask>((ref) {
  return DeleteTask(ref.watch(taskRepositoryProvider));
});

final updateTaskStatusUseCaseProvider = Provider<UpdateTaskStatus>((ref) {
  return UpdateTaskStatus(ref.watch(taskRepositoryProvider));
});

/// Observes tasks for the currently authenticated user.
/// Emits an empty list when signed out so user data is never retained across sessions.
final tasksStreamProvider = StreamProvider.autoDispose<List<Task>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return Stream.value(const <Task>[]);
  }
  return ref.watch(getTasksUseCaseProvider).watch(user.uid);
});

/// Provides tasks sorted from earliest due date to latest, with deterministic
/// secondary ordering by creation timestamp.
List<Task> sortTasksByDueDate(List<Task> tasks) {
  final sorted = List<Task>.from(tasks)
    ..sort((a, b) {
      final dueCompare = a.dueDate.compareTo(b.dueDate);
      if (dueCompare != 0) return dueCompare;
      return a.createdAt.compareTo(b.createdAt);
    });
  return sorted;
}

final sortedTasksProvider = Provider.autoDispose<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  return tasksAsync.whenData(sortTasksByDueDate);
});

/// Retrieves a single task by ID for the currently authenticated user.
final taskByIdProvider = FutureProvider.autoDispose.family<Task?, String>((
  ref,
  taskId,
) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return null;
  }
  return ref
      .watch(getTasksUseCaseProvider)
      .byId(userId: user.uid, taskId: taskId);
});

/// Manages task mutation loading and error states.
final taskControllerProvider =
    AsyncNotifierProvider.autoDispose<TaskController, void>(TaskController.new);

class TaskController extends AsyncNotifier<void> {
  @override
  void build() {
    // Initial idle state.
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
    TaskStatus status = TaskStatus.pending,
  }) async {
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null) {
      state = AsyncError(
        const AppFirestoreException('You must be signed in to create a task.'),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    final now = DateTime.now();
    final task = Task(
      id: '',
      userId: user.uid,
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      status: status,
      createdAt: now,
      updatedAt: now,
    );

    final result = await AsyncValue.guard(() async {
      await ref.read(addTaskUseCaseProvider).call(task);
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  Future<bool> updateTask({
    required Task existingTask,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
    required TaskStatus status,
  }) async {
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null || user.uid != existingTask.userId) {
      state = AsyncError(
        const AppFirestoreException(
          'You are not authorized to update this task.',
        ),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    final updated = existingTask.copyWith(
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      status: status,
      updatedAt: DateTime.now(),
    );

    final result = await AsyncValue.guard(() async {
      await ref.read(updateTaskUseCaseProvider).call(updated);
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  Future<bool> deleteTask(String taskId) async {
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null) {
      state = AsyncError(
        const AppFirestoreException('You must be signed in to delete a task.'),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(deleteTaskUseCaseProvider)
          .call(userId: user.uid, taskId: taskId);
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  Future<bool> updateTaskStatus({
    required Task task,
    required TaskStatus status,
  }) async {
    if (task.status == status) return true;

    final user = ref.read(authStateProvider).asData?.value;
    if (user == null || user.uid != task.userId) {
      state = AsyncError(
        const AppFirestoreException(
          'You are not authorized to update this task.',
        ),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(updateTaskStatusUseCaseProvider)
          .call(userId: user.uid, taskId: task.id, status: status);
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }

  static String readableError(Object error) {
    if (error is AppFirestoreException) {
      return error.message;
    }
    return 'Unable to complete the task operation. Please try again.';
  }
}
