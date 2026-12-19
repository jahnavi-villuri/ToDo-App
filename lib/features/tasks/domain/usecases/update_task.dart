import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Updates an existing task's editable fields.
class UpdateTask {
  const UpdateTask(this._repository);

  final TaskRepository _repository;

  Future<void> call(Task task) => _repository.updateTask(task);
}
