import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Updates only the status of an existing task.
class UpdateTaskStatus {
  const UpdateTaskStatus(this._repository);

  final TaskRepository _repository;

  Future<void> call({
    required String userId,
    required String taskId,
    required TaskStatus status,
  }) {
    return _repository.updateTaskStatus(
      userId: userId,
      taskId: taskId,
      status: status,
    );
  }
}
