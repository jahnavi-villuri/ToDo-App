import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:todo/core/theme/app_theme.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:todo/features/tasks/presentation/providers/task_provider.dart';
import 'package:todo/features/tasks/presentation/screens/dashboard_screen.dart';
import 'package:todo/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:todo/features/tasks/presentation/widgets/status_selector.dart';
import 'package:todo/features/tasks/presentation/widgets/task_card.dart';
import 'package:todo/features/tasks/presentation/widgets/task_filter_bar.dart';

void main() {
  Task task({
    String id = 'task-1',
    String title = 'Deliver package',
    TaskStatus status = TaskStatus.pending,
  }) {
    return Task(
      id: id,
      userId: 'uid-1',
      title: title,
      description: 'Downtown delivery',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.high,
      status: status,
      createdAt: DateTime(2026, 1, 10),
      updatedAt: DateTime(2026, 1, 11),
    );
  }

  Widget app(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('TaskCard displays title, priority, and callbacks', (
    tester,
  ) async {
    var statusChanged = false;
    var deleted = false;
    await tester.pumpWidget(
      app(
        TaskCard(
          task: task(),
          onStatusChanged: (_) => statusChanged = true,
          onDelete: () => deleted = true,
        ),
      ),
    );

    expect(find.text('Deliver package'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete task'));
    await tester.pump();
    expect(deleted, isTrue);

    await tester.tap(find.byTooltip('Change status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pump();
    expect(statusChanged, isTrue);
  });

  testWidgets('TaskCard shows overdue indicator for past pending task', (
    tester,
  ) async {
    final overdue = task().copyWith(
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    );
    await tester.pumpWidget(app(TaskCard(task: overdue)));
    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('StatusSelector invokes callback for selected status', (
    tester,
  ) async {
    TaskStatus? selected;
    await tester.pumpWidget(
      app(
        StatusSelector(
          selectedStatus: TaskStatus.pending,
          onChanged: (status) => selected = status,
        ),
      ),
    );

    await tester.tap(find.text('Completed'));
    await tester.pump();
    expect(selected, TaskStatus.completed);
  });

  testWidgets('TaskFilterBar updates priority and status filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const TaskFilterBar(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
        ],
      ),
    );

    await tester.tap(find.text('High'));
    await tester.pump();
    await tester.tap(find.text('Completed'));
    await tester.pump();
    expect(find.text('Clear'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(find.text('Clear'), findsNothing);
  });

  testWidgets('TaskFormScreen create form validates title and due date', (
    tester,
  ) async {
    await tester.pumpWidget(app(const TaskFormScreen()));

    await tester.tap(find.text('Save Task'));
    await tester.pump();
    expect(find.text('Please enter a task title.'), findsOneWidget);
    expect(find.text('Please select a due date.'), findsOneWidget);
  });

  testWidgets('TaskFormScreen edit form is prefilled', (tester) async {
    await tester.pumpWidget(app(TaskFormScreen(initialTask: task())));

    expect(find.text('Edit Task'), findsOneWidget);
    expect(find.text('Deliver package'), findsOneWidget);
    expect(find.text('Downtown delivery'), findsOneWidget);
  });

  testWidgets('DashboardScreen loading state', (tester) async {
    await tester.pumpWidget(
      app(
        const DashboardScreen(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
          sortedTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.loading(),
          ),
          filteredTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.loading(),
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('DashboardScreen empty state', (tester) async {
    await tester.pumpWidget(
      app(
        const DashboardScreen(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
          sortedTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.data(<Task>[]),
          ),
          filteredTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.data(<Task>[]),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('DashboardScreen error state', (tester) async {
    await tester.pumpWidget(
      app(
        const DashboardScreen(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
          sortedTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.data(<Task>[]),
          ),
          filteredTasksProvider.overrideWith(
            (ref) => AsyncValue<List<Task>>.error(
              Exception('load failed'),
              StackTrace.current,
            ),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Unable to complete'), findsOneWidget);
  });

  testWidgets('DashboardScreen empty-filtered state', (tester) async {
    await tester.pumpWidget(
      app(
        const DashboardScreen(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
          sortedTasksProvider.overrideWith(
            (ref) => AsyncValue<List<Task>>.data(<Task>[task()]),
          ),
          filteredTasksProvider.overrideWith(
            (ref) => const AsyncValue<List<Task>>.data(<Task>[]),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Low'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('No matching tasks'), findsOneWidget);
  });

  testWidgets('DashboardScreen populated state', (tester) async {
    await tester.pumpWidget(
      app(
        const DashboardScreen(),
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(
              const AppUser(
                uid: 'uid-1',
                email: 'worker@example.com',
                displayName: 'Worker',
              ),
            ),
          ),
          sortedTasksProvider.overrideWith(
            (ref) => AsyncValue<List<Task>>.data(<Task>[task()]),
          ),
          filteredTasksProvider.overrideWith(
            (ref) => AsyncValue<List<Task>>.data(<Task>[task()]),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Deliver package'), findsOneWidget);
  });
}
