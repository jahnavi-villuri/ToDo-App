/// Exception thrown when an authentication operation fails.
class AppAuthException implements Exception {
  const AppAuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Exception thrown when a Firestore operation fails.
class AppFirestoreException implements Exception {
  const AppFirestoreException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}
