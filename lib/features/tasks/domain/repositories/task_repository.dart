import 'package:todo/features/tasks/domain/entities/task.dart';

/// Contract for user-scoped task persistence and observation.
abstract interface class TaskRepository {
  Stream<List<Task>> watchTasks(String userId);

  Future<List<Task>> getTasks(String userId);

  Future<Task?> getTaskById({
    required String userId,
    required String taskId,
  });

  Future<Task> createTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask({
    required String userId,
    required String taskId,
  });

  Future<void> updateTaskStatus({
    required String userId,
    required String taskId,
    required TaskStatus status,
  });
}
