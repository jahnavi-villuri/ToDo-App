import 'package:todo/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:todo/features/auth/data/datasources/user_remote_data_source.dart';
import 'package:todo/features/auth/data/models/user_model.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/domain/repositories/auth_repository.dart';

/// Coordinates Firebase Authentication and Firestore user profile operations.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource authRemoteDataSource,
    required UserRemoteDataSource userRemoteDataSource,
  })  : _authRemoteDataSource = authRemoteDataSource,
        _userRemoteDataSource = userRemoteDataSource;

  final AuthRemoteDataSource _authRemoteDataSource;
  final UserRemoteDataSource _userRemoteDataSource;

  @override
  Stream<AppUser?> watchAuthState() {
    return _authRemoteDataSource.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return null;
      }

      final profile =
          await _userRemoteDataSource.getUserProfile(firebaseUser.uid);
      return profile ?? UserModel.fromFirebaseUser(firebaseUser);
    });
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final authUser = await _authRemoteDataSource.login(
      email: email,
      password: password,
    );
    final profile = await _userRemoteDataSource.getUserProfile(authUser.uid);
    return profile ?? authUser;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final authUser = await _authRemoteDataSource.register(
      name: name,
      email: email,
      password: password,
    );

    try {
      await _userRemoteDataSource.createUserProfile(authUser);
      return authUser;
    } catch (_) {
      await _authRemoteDataSource.rollbackCurrentUser();
      rethrow;
    }
  }

  @override
  Future<void> logout() => _authRemoteDataSource.logout();
}
