import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo/core/constants/firebase_constants.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/features/auth/data/models/user_model.dart';

/// Remote data source dedicated to Firestore user profile documents (`users/{uid}`).
class UserRemoteDataSource {
  const UserRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid);
  }

  Future<void> createUserProfile(UserModel user) async {
    try {
      await _userDoc(user.uid).set(user.toFirestore(isNew: true));
    } on FirebaseException catch (e) {
      throw AppAuthException(
        _mapFirestoreError(e.code),
        code: e.code,
      );
    } catch (_) {
      throw const AppAuthException(
        'Could not save your profile. Please check your connection and try again.',
      );
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final snapshot = await _userDoc(uid).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        return null;
      }
      return UserModel.fromFirestore(data, uid);
    } catch (_) {
      return null;
    }
  }

  String _mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Permission denied while creating your profile.';
      case 'unavailable':
        return 'Service is temporarily unavailable. Please try again.';
      default:
        return 'Could not complete profile setup. Please try again.';
    }
  }
}
