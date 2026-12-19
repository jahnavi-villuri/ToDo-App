/// Priority levels for a gig worker task.
enum TaskPriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

/// Lifecycle statuses for a task. Overdue is derived, never persisted here.
enum TaskStatus {
  pending,
  notCompleted,
  completed;

  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.notCompleted:
        return 'Not Completed';
      case TaskStatus.completed:
        return 'Completed';
    }
  }
}

/// Pure domain entity representing a user-owned task.
class Task {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.dueDate,
    required this.priority,
    this.status = TaskStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Derived overdue indicator: true when due date has passed and not completed.
  bool isOverdue({DateTime? referenceTime}) {
    if (status == TaskStatus.completed) {
      return false;
    }
    return dueDate.isBefore(referenceTime ?? DateTime.now());
  }

  /// Validates required domain invariants before persistence.
  void validate() {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Owner UID is required.');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title is required.');
    }
  }

  Task copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.userId == userId &&
        other.title == title &&
        other.description == description &&
        other.dueDate == dueDate &&
        other.priority == priority &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        title,
        description,
        dueDate,
        priority,
        status,
        createdAt,
        updatedAt,
      );
}
