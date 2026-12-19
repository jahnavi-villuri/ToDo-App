import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/core/providers/firebase_providers.dart';
import 'package:todo/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:todo/features/auth/data/datasources/user_remote_data_source.dart';
import 'package:todo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/domain/repositories/auth_repository.dart';
import 'package:todo/features/auth/domain/usecases/login_user.dart';
import 'package:todo/features/auth/domain/usecases/logout_user.dart';
import 'package:todo/features/auth/domain/usecases/register_user.dart';
import 'package:todo/features/auth/domain/usecases/watch_auth_state.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(
    firebaseAuth: ref.watch(firebaseAuthProvider),
  );
});

final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  return UserRemoteDataSource(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    authRemoteDataSource: ref.watch(authRemoteDataSourceProvider),
    userRemoteDataSource: ref.watch(userRemoteDataSourceProvider),
  );
});

final watchAuthStateUseCaseProvider = Provider<WatchAuthState>((ref) {
  return WatchAuthState(ref.watch(authRepositoryProvider));
});

final loginUserUseCaseProvider = Provider<LoginUser>((ref) {
  return LoginUser(ref.watch(authRepositoryProvider));
});

final registerUserUseCaseProvider = Provider<RegisterUser>((ref) {
  return RegisterUser(ref.watch(authRepositoryProvider));
});

final logoutUserUseCaseProvider = Provider<LogoutUser>((ref) {
  return LogoutUser(ref.watch(authRepositoryProvider));
});

/// Reactive stream of the currently authenticated [AppUser], or `null`.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(watchAuthStateUseCaseProvider).call();
});

/// Manages login, registration, and logout loading/error states.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  void build() {
    // Initial idle state.
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref.read(loginUserUseCaseProvider).call(
            email: email,
            password: password,
          );
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref.read(registerUserUseCaseProvider).call(
            name: name,
            email: email,
            password: password,
          );
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  Future<bool> logout() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref.read(logoutUserUseCaseProvider).call();
    });
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }

  static String readableError(Object error) {
    if (error is AppAuthException) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
