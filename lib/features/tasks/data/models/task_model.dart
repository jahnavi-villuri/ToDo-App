import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo/core/constants/firebase_constants.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';

/// Data model mapping between Firestore task documents and [Task] entities.
class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    required super.dueDate,
    required super.priority,
    super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      userId: task.userId,
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      priority: task.priority,
      status: task.status,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }

  factory TaskModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return TaskModel.fromMap(data, doc.id);
  }

  factory TaskModel.fromMap(Map<String, dynamic> data, String id) {
    final now = DateTime.now();
    return TaskModel(
      id: id,
      userId: _parseString(data[FirebaseConstants.fieldUserId]),
      title: _parseString(data[FirebaseConstants.fieldTitle]),
      description: _parseString(data[FirebaseConstants.fieldDescription]),
      dueDate: _parseTimestamp(data[FirebaseConstants.fieldDueDate], now),
      priority: _parsePriority(data[FirebaseConstants.fieldPriority]),
      status: _parseStatus(data[FirebaseConstants.fieldStatus]),
      createdAt: _parseTimestamp(data[FirebaseConstants.fieldCreatedAt], now),
      updatedAt: _parseTimestamp(data[FirebaseConstants.fieldUpdatedAt], now),
    );
  }

  Task toEntity() {
    return Task(
      id: id,
      userId: userId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Serializes a new task document for Firestore creation.
  Map<String, dynamic> toFirestoreCreate() {
    return <String, dynamic>{
      FirebaseConstants.fieldUserId: userId,
      FirebaseConstants.fieldTitle: title.trim(),
      FirebaseConstants.fieldDescription: description.trim(),
      FirebaseConstants.fieldDueDate: Timestamp.fromDate(dueDate),
      FirebaseConstants.fieldPriority: priority.name,
      FirebaseConstants.fieldStatus: status.name,
      FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  /// Serializes mutable fields for Firestore update, preserving `userId` and `createdAt`.
  Map<String, dynamic> toFirestoreUpdate() {
    return <String, dynamic>{
      FirebaseConstants.fieldTitle: title.trim(),
      FirebaseConstants.fieldDescription: description.trim(),
      FirebaseConstants.fieldDueDate: Timestamp.fromDate(dueDate),
      FirebaseConstants.fieldPriority: priority.name,
      FirebaseConstants.fieldStatus: status.name,
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  static String _parseString(Object? value) {
    return value is String ? value : '';
  }

  static DateTime _parseTimestamp(Object? value, DateTime fallback) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return fallback;
  }

  static TaskPriority _parsePriority(Object? value) {
    if (value is String) {
      for (final item in TaskPriority.values) {
        if (item.name == value) {
          return item;
        }
      }
    }
    return TaskPriority.medium;
  }

  static TaskStatus _parseStatus(Object? value) {
    if (value is String) {
      for (final item in TaskStatus.values) {
        if (item.name == value) {
          return item;
        }
      }
    }
    return TaskStatus.pending;
  }
}
