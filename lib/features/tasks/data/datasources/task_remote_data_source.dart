import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo/core/constants/firebase_constants.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/features/tasks/data/models/task_model.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';

/// Firestore data source scoped strictly to `users/{uid}/tasks/{taskId}`.
class TaskRemoteDataSource {
  const TaskRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksCollection(String userId) {
    if (userId.trim().isEmpty) {
      throw const AppFirestoreException('User authentication is required.');
    }
    return _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(userId)
        .collection(FirebaseConstants.tasksCollection);
  }

  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasksCollection(userId)
        .orderBy(FirebaseConstants.fieldDueDate)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(TaskModel.fromFirestore)
              .toList(growable: false),
        );
  }

  Future<List<TaskModel>> getTasks(String userId) async {
    try {
      final snapshot = await _tasksCollection(userId)
          .orderBy(FirebaseConstants.fieldDueDate)
          .get();
      return snapshot.docs
          .map(TaskModel.fromFirestore)
          .toList(growable: false);
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to load tasks right now. Please try again.',
      );
    }
  }

  Future<TaskModel?> getTaskById({
    required String userId,
    required String taskId,
  }) async {
    try {
      final doc = await _tasksCollection(userId).doc(taskId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return TaskModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to load task details right now. Please try again.',
      );
    }
  }

  Future<TaskModel> createTask(TaskModel task) async {
    try {
      task.validate();
      final docRef = _tasksCollection(task.userId).doc();
      final scopedTask = TaskModel.fromEntity(task.copyWith(id: docRef.id));
      await docRef.set(scopedTask.toFirestoreCreate());
      return scopedTask;
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } on ArgumentError catch (e) {
      throw AppFirestoreException(e.message?.toString() ?? 'Invalid task data.');
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to create task right now. Please try again.',
      );
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      task.validate();
      if (task.id.trim().isEmpty) {
        throw const AppFirestoreException('Task ID is required for updates.');
      }
      await _tasksCollection(task.userId)
          .doc(task.id)
          .update(task.toFirestoreUpdate());
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } on ArgumentError catch (e) {
      throw AppFirestoreException(e.message?.toString() ?? 'Invalid task data.');
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to update task right now. Please try again.',
      );
    }
  }

  Future<void> updateTaskStatus({
    required String userId,
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      if (taskId.trim().isEmpty) {
        throw const AppFirestoreException('Task ID is required.');
      }
      await _tasksCollection(userId).doc(taskId).update(<String, dynamic>{
        FirebaseConstants.fieldStatus: status.name,
        FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to update task status right now. Please try again.',
      );
    }
  }

  Future<void> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    try {
      if (taskId.trim().isEmpty) {
        throw const AppFirestoreException('Task ID is required for deletion.');
      }
      await _tasksCollection(userId).doc(taskId).delete();
    } on FirebaseException catch (e) {
      throw AppFirestoreException(_mapFirestoreError(e.code), code: e.code);
    } on AppFirestoreException {
      rethrow;
    } catch (_) {
      throw const AppFirestoreException(
        'Unable to delete task right now. Please try again.',
      );
    }
  }

  String _mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'You do not have permission to access this task.';
      case 'not-found':
        return 'The requested task could not be found.';
      case 'unavailable':
        return 'Service is temporarily unavailable. Please check your connection.';
      default:
        return 'A database error occurred. Please try again.';
    }
  }
}
