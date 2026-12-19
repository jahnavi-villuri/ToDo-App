import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Retrieves or observes tasks belonging to a specific user.
class GetTasks {
  const GetTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<Task>> watch(String userId) => _repository.watchTasks(userId);

  Future<List<Task>> fetch(String userId) => _repository.getTasks(userId);

  Future<Task?> byId({
    required String userId,
    required String taskId,
  }) {
    return _repository.getTaskById(userId: userId, taskId: taskId);
  }
}
