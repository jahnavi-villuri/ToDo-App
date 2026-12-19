import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Deletes a task owned by the authenticated user.
class DeleteTask {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  Future<void> call({
    required String userId,
    required String taskId,
  }) {
    return _repository.deleteTask(userId: userId, taskId: taskId);
  }
}
