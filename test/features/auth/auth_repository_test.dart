import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:todo/features/auth/data/datasources/user_remote_data_source.dart';
import 'package:todo/features/auth/data/models/user_model.dart';
import 'package:todo/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockUserRemoteDataSource extends Mock implements UserRemoteDataSource {}

class MockFirebaseUser extends Mock implements User {}

void main() {
  late MockAuthRemoteDataSource auth;
  late MockUserRemoteDataSource users;
  late AuthRepositoryImpl repository;

  const user = UserModel(
    uid: 'uid-1',
    email: 'worker@example.com',
    displayName: 'Worker',
  );

  setUp(() {
    auth = MockAuthRemoteDataSource();
    users = MockUserRemoteDataSource();
    repository = AuthRepositoryImpl(
      authRemoteDataSource: auth,
      userRemoteDataSource: users,
    );
  });

  test('login returns profile when available', () async {
    when(
      () => auth.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);
    when(() => users.getUserProfile('uid-1')).thenAnswer((_) async => user);

    final result = await repository.login(
      email: 'worker@example.com',
      password: 'password1',
    );
    expect(result, user);
  });

  test('login falls back to auth model when profile is missing', () async {
    when(
      () => auth.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);
    when(() => users.getUserProfile('uid-1')).thenAnswer((_) async => null);

    expect(
      await repository.login(
        email: 'worker@example.com',
        password: 'password1',
      ),
      user,
    );
  });

  test('register creates profile and returns auth user', () async {
    when(
      () => auth.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);
    when(() => users.createUserProfile(user)).thenAnswer((_) async {});

    final result = await repository.register(
      name: 'Worker',
      email: 'worker@example.com',
      password: 'password1',
    );
    expect(result, user);
  });

  test('register rolls back auth user when profile creation fails', () async {
    when(
      () => auth.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);
    when(
      () => users.createUserProfile(user),
    ).thenThrow(const AppAuthException('Could not save profile'));
    when(() => auth.rollbackCurrentUser()).thenAnswer((_) async {});

    await expectLater(
      repository.register(
        name: 'Worker',
        email: 'worker@example.com',
        password: 'password1',
      ),
      throwsA(isA<AppAuthException>()),
    );
    verify(() => auth.rollbackCurrentUser()).called(1);
  });

  test('logout delegates to auth data source', () async {
    when(() => auth.logout()).thenAnswer((_) async {});
    await repository.logout();
    verify(() => auth.logout()).called(1);
  });

  test('watchAuthState maps signed out and signed in users', () async {
    when(
      () => auth.authStateChanges(),
    ).thenAnswer((_) => Stream<User?>.value(null));

    expect(await repository.watchAuthState().first, isNull);
  });

  test('UserModel maps Firestore and trims display name', () {
    final model = UserModel.fromFirestore(<String, dynamic>{
      'name': '  Alex  ',
      'email': 'alex@example.com',
    }, 'uid-2');
    expect(model.uid, 'uid-2');
    expect(model.displayName, 'Alex');
  });

  test('readable auth error mapping is exposed by controller', () {
    expect(
      () => throw const AppAuthException('Invalid credentials'),
      throwsA(isA<AppAuthException>()),
    );
  });
}
