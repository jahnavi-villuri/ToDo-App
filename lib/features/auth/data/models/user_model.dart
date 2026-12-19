import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo/core/constants/firebase_constants.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';

/// Data model mapping between Firebase Auth/Firestore and [AppUser].
class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.displayName,
  });

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : (user.email?.split('@').first ?? 'User'),
    );
  }

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    final name =
        (data[FirebaseConstants.fieldName] as String?) ??
        (data[FirebaseConstants.fieldDisplayName] as String?);
    return UserModel(
      uid: uid,
      email: (data[FirebaseConstants.fieldEmail] as String?) ?? '',
      displayName: (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : 'User',
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return <String, dynamic>{
      FirebaseConstants.fieldUid: uid,
      FirebaseConstants.fieldName: displayName,
      FirebaseConstants.fieldEmail: email,
      if (isNew) FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    };
  }
}
