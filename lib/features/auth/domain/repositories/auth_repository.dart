import 'package:todo/features/auth/domain/entities/app_user.dart';

/// Contract for authentication and user profile persistence operations.
abstract interface class AuthRepository {
  Stream<AppUser?> watchAuthState();

  Future<AppUser> login({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout();
}
