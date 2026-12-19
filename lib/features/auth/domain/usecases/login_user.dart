import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/domain/repositories/auth_repository.dart';

/// Signs in an existing user with email and password.
class LoginUser {
  const LoginUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}
