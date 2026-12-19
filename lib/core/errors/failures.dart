/// Base failure type for domain-level error handling.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

/// Failure originating from authentication operations.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Failure originating from remote database operations.
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}
