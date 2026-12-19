import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  return TaskRemoteDataSource(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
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

/// Retrieves a single task by ID for the currently authenticated user.
final taskByIdProvider =
    FutureProvider.autoDispose.family<Task?, String>((ref, taskId) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return null;
  }
  return ref.watch(getTasksUseCaseProvider).byId(
        userId: user.uid,
        taskId: taskId,
      );
});
