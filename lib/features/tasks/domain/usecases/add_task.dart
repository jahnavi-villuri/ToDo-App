import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Creates a new task for the authenticated user.
class AddTask {
  const AddTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call(Task task) => _repository.createTask(task);
}
