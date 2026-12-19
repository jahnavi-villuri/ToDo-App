import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todo/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:todo/features/tasks/data/models/task_model.dart';
import 'package:todo/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/domain/repositories/task_repository.dart';
import 'package:todo/features/tasks/domain/usecases/add_task.dart';
import 'package:todo/features/tasks/domain/usecases/delete_task.dart';
import 'package:todo/features/tasks/domain/usecases/get_tasks.dart';
import 'package:todo/features/tasks/domain/usecases/update_task.dart';
import 'package:todo/features/tasks/domain/usecases/update_task_status.dart';

class MockTaskRemoteDataSource extends Mock implements TaskRemoteDataSource {}

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  final task = Task(
    id: 'task-1',
    userId: 'uid-1',
    title: 'Deliver package',
    description: 'Downtown',
    dueDate: DateTime(2026, 1, 20),
    priority: TaskPriority.high,
    status: TaskStatus.pending,
    createdAt: DateTime(2026, 1, 10),
    updatedAt: DateTime(2026, 1, 11),
  );

  setUpAll(() {
    registerFallbackValue(TaskModel.fromEntity(task));
  });

  group('TaskRepositoryImpl', () {
    late MockTaskRemoteDataSource remote;
    late TaskRepositoryImpl repository;

    setUp(() {
      remote = MockTaskRemoteDataSource();
      repository = TaskRepositoryImpl(remote);
    });

    test('watchTasks maps models to entities', () async {
      when(() => remote.watchTasks('uid-1')).thenAnswer(
        (_) => Stream.value(<TaskModel>[TaskModel.fromEntity(task)]),
      );

      expect(await repository.watchTasks('uid-1').first, <Task>[task]);
    });

    test('getTasks maps models to entities', () async {
      when(
        () => remote.getTasks('uid-1'),
      ).thenAnswer((_) async => <TaskModel>[TaskModel.fromEntity(task)]);
      expect(await repository.getTasks('uid-1'), <Task>[task]);
    });

    test('getTaskById maps model or null', () async {
      when(
        () => remote.getTaskById(userId: 'uid-1', taskId: 'task-1'),
      ).thenAnswer((_) async => TaskModel.fromEntity(task));
      expect(
        await repository.getTaskById(userId: 'uid-1', taskId: 'task-1'),
        task,
      );
    });

    test('create and update delegate to remote data source', () async {
      when(
        () => remote.createTask(any()),
      ).thenAnswer((_) async => TaskModel.fromEntity(task));
      when(() => remote.updateTask(any())).thenAnswer((_) async {});

      expect(await repository.createTask(task), task);
      await repository.updateTask(task);
      verify(() => remote.updateTask(any())).called(1);
    });

    test('delete and status update delegate to remote data source', () async {
      when(
        () => remote.deleteTask(userId: 'uid-1', taskId: 'task-1'),
      ).thenAnswer((_) async {});
      when(
        () => remote.updateTaskStatus(
          userId: 'uid-1',
          taskId: 'task-1',
          status: TaskStatus.completed,
        ),
      ).thenAnswer((_) async {});

      await repository.deleteTask(userId: 'uid-1', taskId: 'task-1');
      await repository.updateTaskStatus(
        userId: 'uid-1',
        taskId: 'task-1',
        status: TaskStatus.completed,
      );
      verify(
        () => remote.deleteTask(userId: 'uid-1', taskId: 'task-1'),
      ).called(1);
    });
  });

  group('use cases', () {
    late MockTaskRepository repository;

    setUp(() {
      repository = MockTaskRepository();
    });

    test('AddTask, GetTasks, and UpdateTask', () async {
      when(() => repository.createTask(task)).thenAnswer((_) async => task);
      when(
        () => repository.getTasks('uid-1'),
      ).thenAnswer((_) async => <Task>[task]);
      when(() => repository.updateTask(task)).thenAnswer((_) async {});

      expect(await AddTask(repository).call(task), task);
      expect(await GetTasks(repository).fetch('uid-1'), <Task>[task]);
      await UpdateTask(repository).call(task);
    });

    test('DeleteTask and UpdateTaskStatus', () async {
      when(
        () => repository.deleteTask(userId: 'uid-1', taskId: 'task-1'),
      ).thenAnswer((_) async {});
      when(
        () => repository.updateTaskStatus(
          userId: 'uid-1',
          taskId: 'task-1',
          status: TaskStatus.completed,
        ),
      ).thenAnswer((_) async {});

      await DeleteTask(repository).call(userId: 'uid-1', taskId: 'task-1');
      await UpdateTaskStatus(
        repository,
      ).call(userId: 'uid-1', taskId: 'task-1', status: TaskStatus.completed);

      verify(
        () => repository.deleteTask(userId: 'uid-1', taskId: 'task-1'),
      ).called(1);
    });
  });
}
