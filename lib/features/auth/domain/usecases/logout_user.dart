import 'package:todo/features/auth/domain/repositories/auth_repository.dart';

/// Signs out the currently authenticated user.
class LogoutUser {
  const LogoutUser(this._repository);

  final AuthRepository _repository;

  Future<void> call() {
    return _repository.logout();
  }
}
