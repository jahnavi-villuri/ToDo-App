import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/features/auth/data/models/user_model.dart';

/// Remote data source dedicated to Firebase Authentication operations.
class AuthRemoteDataSource {
  const AuthRemoteDataSource({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  final FirebaseAuth _firebaseAuth;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AppAuthException(
          'Unable to complete sign in. Please try again.',
        );
      }
      return UserModel.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapFirebaseAuthError(e.code), code: e.code);
    } on AppAuthException {
      rethrow;
    } catch (_) {
      throw const AppAuthException(
        'An unexpected error occurred while signing in. Please try again.',
      );
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final trimmedName = name.trim();
      final trimmedEmail = email.trim();

      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AppAuthException(
          'Unable to create your account. Please try again.',
        );
      }

      await user.updateDisplayName(trimmedName);

      return UserModel(
        uid: user.uid,
        email: trimmedEmail,
        displayName: trimmedName,
      );
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapFirebaseAuthError(e.code), code: e.code);
    } on AppAuthException {
      rethrow;
    } catch (_) {
      throw const AppAuthException(
        'An unexpected error occurred during registration. Please try again.',
      );
    }
  }

  /// Cleans up a newly created auth user if profile initialization fails.
  Future<void> rollbackCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } catch (_) {
      try {
        await _firebaseAuth.signOut();
      } catch (_) {
        // Best-effort cleanup.
      }
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapFirebaseAuthError(e.code), code: e.code);
    } catch (_) {
      throw const AppAuthException(
        'Unable to sign out right now. Please try again.',
      );
    }
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address format is not valid.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account was found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 8 characters).';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled for this project.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
