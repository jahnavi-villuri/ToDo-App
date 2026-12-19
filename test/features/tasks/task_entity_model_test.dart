import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/core/constants/firebase_constants.dart';
import 'package:todo/features/tasks/data/models/task_model.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';

void main() {
  Task buildTask({
    String id = 'task-1',
    TaskStatus status = TaskStatus.pending,
  }) {
    return Task(
      id: id,
      userId: 'uid-1',
      title: 'Deliver package',
      description: 'At downtown',
      dueDate: DateTime(2026, 1, 20),
      priority: TaskPriority.high,
      status: status,
      createdAt: DateTime(2026, 1, 10),
      updatedAt: DateTime(2026, 1, 11),
    );
  }

  group('Task', () {
    test('isOverdue only applies to non-completed tasks', () {
      final reference = DateTime(2026, 1, 15);
      expect(buildTask().isOverdue(referenceTime: reference), isFalse);
      expect(
        buildTask(
          status: TaskStatus.completed,
        ).isOverdue(referenceTime: reference),
        isFalse,
      );

      final overdue = buildTask().copyWith(dueDate: DateTime(2026, 1, 14));
      expect(overdue.isOverdue(referenceTime: reference), isTrue);
      expect(
        overdue
            .copyWith(status: TaskStatus.notCompleted)
            .isOverdue(referenceTime: reference),
        isTrue,
      );
    });

    test('validate rejects missing owner or title', () {
      expect(
        () => buildTask().copyWith(userId: ' ').validate(),
        throwsArgumentError,
      );
      expect(
        () => buildTask().copyWith(title: ' ').validate(),
        throwsArgumentError,
      );
      expect(() => buildTask().validate(), returnsNormally);
    });

    test('equality and copyWith preserve values', () {
      final task = buildTask();
      expect(task, buildTask());
      expect(task.copyWith(title: 'New title').title, 'New title');
      expect(
        task.copyWith(status: TaskStatus.completed).status,
        TaskStatus.completed,
      );
      expect(task.hashCode, buildTask().hashCode);
    });
  });

  group('TaskModel', () {
    test('fromMap parses values and maps malformed fields safely', () {
      final now = DateTime(2026, 2, 1);
      final model = TaskModel.fromMap(<String, dynamic>{
        FirebaseConstants.fieldUserId: 'uid-1',
        FirebaseConstants.fieldTitle: 'Valid title',
        FirebaseConstants.fieldDescription: 42,
        FirebaseConstants.fieldDueDate: Timestamp.fromDate(now),
        FirebaseConstants.fieldPriority: 'unknown',
        FirebaseConstants.fieldStatus: 'bad-status',
        FirebaseConstants.fieldCreatedAt: now,
        FirebaseConstants.fieldUpdatedAt: 'not-a-date',
      }, 'task-1');

      expect(model.id, 'task-1');
      expect(model.userId, 'uid-1');
      expect(model.title, 'Valid title');
      expect(model.description, '');
      expect(model.dueDate, now);
      expect(model.priority, TaskPriority.medium);
      expect(model.status, TaskStatus.pending);
      expect(model.createdAt, now);
      expect(model.updatedAt, isA<DateTime>());
    });

    test('create serialization trims fields and uses server timestamps', () {
      final model = TaskModel.fromEntity(
        buildTask().copyWith(
          title: '  Trim me  ',
          description: '  Description  ',
        ),
      );
      final map = model.toFirestoreCreate();

      expect(map[FirebaseConstants.fieldUserId], 'uid-1');
      expect(map[FirebaseConstants.fieldTitle], 'Trim me');
      expect(map[FirebaseConstants.fieldDescription], 'Description');
      expect(map[FirebaseConstants.fieldPriority], 'high');
      expect(map[FirebaseConstants.fieldStatus], 'pending');
      expect(map[FirebaseConstants.fieldDueDate], isA<Timestamp>());
      expect(map[FirebaseConstants.fieldCreatedAt], isA<FieldValue>());
      expect(map[FirebaseConstants.fieldUpdatedAt], isA<FieldValue>());
    });

    test('update serialization preserves immutable fields', () {
      final model = TaskModel.fromEntity(buildTask());
      final map = model.toFirestoreUpdate();

      expect(map, isNot(contains(FirebaseConstants.fieldUserId)));
      expect(map, isNot(contains(FirebaseConstants.fieldCreatedAt)));
      expect(map[FirebaseConstants.fieldUpdatedAt], isA<FieldValue>());
    });

    test('fromEntity and toEntity round trip', () {
      final entity = buildTask();
      final model = TaskModel.fromEntity(entity);
      expect(model.toEntity(), entity);
    });
  });
}
