/// Centralized Firestore collection and field names.
abstract final class FirebaseConstants {
  // Collections
  static const String usersCollection = 'users';
  static const String profileCollection = 'profile';
  static const String tasksCollection = 'tasks';

  // User document fields
  static const String fieldUid = 'uid';
  static const String fieldName = 'name';
  static const String fieldEmail = 'email';
  static const String fieldDisplayName = 'displayName';

  // Task document fields
  static const String fieldUserId = 'userId';
  static const String fieldTitle = 'title';
  static const String fieldDescription = 'description';
  static const String fieldDueDate = 'dueDate';
  static const String fieldPriority = 'priority';
  static const String fieldStatus = 'status';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
}
