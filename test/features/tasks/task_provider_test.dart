import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';

void main() {
  const user = AppUser(
    uid: 'uid-1',
    email: 'worker@example.com',
    displayName: 'Worker',
  );

  Task task({
    required String id,
    required DateTime dueDate,
    required DateTime createdAt,
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.pending,
  }) {
    return Task(
      id: id,
      userId: 'uid-1',
      title: 'Task $id',
      dueDate: dueDate,
      priority: priority,
      status: status,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  final tasks = <Task>[
    task(
      id: 'late',
      dueDate: DateTime(2026, 1, 30),
      createdAt: DateTime(2026, 1, 1),
      priority: TaskPriority.low,
      status: TaskStatus.completed,
    ),
    task(
      id: 'early-b',
      dueDate: DateTime(2026, 1, 20),
      createdAt: DateTime(2026, 1, 3),
      priority: TaskPriority.high,
      status: TaskStatus.pending,
    ),
    task(
      id: 'early-a',
      dueDate: DateTime(2026, 1, 20),
      createdAt: DateTime(2026, 1, 2),
      priority: TaskPriority.medium,
      status: TaskStatus.notCompleted,
    ),
  ];

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: [
        authStateProvider.overrideWith((ref) => Stream<AppUser?>.value(user)),
        sortedTasksProvider.overrideWith(
          (ref) => AsyncValue<List<Task>>.data(sortTasksByDueDate(tasks)),
        ),
      ],
    );
  }

  test('sortedTasksProvider sorts due date then createdAt', () {
    final container = createContainer();
    addTearDown(container.dispose);
    final result = container.read(sortedTasksProvider).value!;
    expect(result.map((item) => item.id).toList(), [
      'early-a',
      'early-b',
      'late',
    ]);
  });

  test('filteredTasksProvider supports priorities and statuses', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    container.read(taskFilterProvider.notifier).setPriority(TaskPriority.high);
    expect(
      container.read(filteredTasksProvider).value!.map((e) => e.id),
      <String>['early-b'],
    );

    container.read(taskFilterProvider.notifier).clearFilters();
    container.read(taskFilterProvider.notifier).setStatus(TaskStatus.completed);
    expect(
      container.read(filteredTasksProvider).value!.map((e) => e.id),
      <String>['late'],
    );
  });

  test('filteredTasksProvider combines filters and clears them', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    container
        .read(taskFilterProvider.notifier)
        .setPriority(TaskPriority.medium);
    container
        .read(taskFilterProvider.notifier)
        .setStatus(TaskStatus.notCompleted);
    expect(
      container.read(filteredTasksProvider).value!.map((e) => e.id),
      <String>['early-a'],
    );

    container.read(taskFilterProvider.notifier).clearFilters();
    expect(container.read(filteredTasksProvider).value!.length, 3);
  });

  test('all priority and status filter selections are available', () {
    final container = createContainer();
    addTearDown(container.dispose);

    for (final priority in TaskPriority.values) {
      container.read(taskFilterProvider.notifier).setPriority(priority);
      expect(container.read(taskFilterProvider).selectedPriority, priority);
    }
    container.read(taskFilterProvider.notifier).clearFilters();

    for (final status in TaskStatus.values) {
      container.read(taskFilterProvider.notifier).setStatus(status);
      expect(container.read(taskFilterProvider).selectedStatus, status);
    }
  });
}
