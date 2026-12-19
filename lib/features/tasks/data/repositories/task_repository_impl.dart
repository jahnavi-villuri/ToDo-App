import 'package:todo/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:todo/features/tasks/data/models/task_model.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';

/// Concrete [TaskRepository] backed by [TaskRemoteDataSource].
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._remoteDataSource);

  final TaskRemoteDataSource _remoteDataSource;

  @override
  Stream<List<Task>> watchTasks(String userId) {
    return _remoteDataSource
        .watchTasks(userId)
        .map(
          (models) => models.map((m) => m.toEntity()).toList(growable: false),
        );
  }

  @override
  Future<List<Task>> getTasks(String userId) async {
    final models = await _remoteDataSource.getTasks(userId);
    return models.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<Task?> getTaskById({
    required String userId,
    required String taskId,
  }) async {
    final model = await _remoteDataSource.getTaskById(
      userId: userId,
      taskId: taskId,
    );
    return model?.toEntity();
  }

  @override
  Future<Task> createTask(Task task) async {
    final created = await _remoteDataSource.createTask(
      TaskModel.fromEntity(task),
    );
    return created.toEntity();
  }

  @override
  Future<void> updateTask(Task task) {
    return _remoteDataSource.updateTask(TaskModel.fromEntity(task));
  }

  @override
  Future<void> deleteTask({required String userId, required String taskId}) {
    return _remoteDataSource.deleteTask(userId: userId, taskId: taskId);
  }

  @override
  Future<void> updateTaskStatus({
    required String userId,
    required String taskId,
    required TaskStatus status,
  }) {
    return _remoteDataSource.updateTaskStatus(
      userId: userId,
      taskId: taskId,
      status: status,
    );
  }
}
