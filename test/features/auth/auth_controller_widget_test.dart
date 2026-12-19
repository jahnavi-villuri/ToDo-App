import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:todo/app.dart';
import 'package:todo/core/errors/exceptions.dart';
import 'package:todo/core/theme/app_theme.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/domain/repositories/auth_repository.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/auth/presentation/screens/login_screen.dart';
import 'package:todo/features/auth/presentation/screens/register_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  Widget app(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(theme: AppTheme.lightTheme, home: child),
    );
  }

  testWidgets('LoginScreen validates fields and toggles password visibility', (
    tester,
  ) async {
    final repository = MockAuthRepository();
    await tester.pumpWidget(
      app(
        const LoginScreen(),
        overrides: [
          authStateProvider.overrideWith((ref) => Stream<AppUser?>.value(null)),
          authRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'worker@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password1');
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('LoginScreen shows loading state while login is pending', (
    tester,
  ) async {
    final repository = MockAuthRepository();
    final completer = Completer<AppUser>();
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => completer.future);

    await tester.pumpWidget(
      app(
        const LoginScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'worker@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password1');
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('LoginScreen displays readable error banner', (tester) async {
    final repository = MockAuthRepository();
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AppAuthException('Incorrect email or password'));

    await tester.pumpWidget(
      app(
        const LoginScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'worker@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password1');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password'), findsOneWidget);
  });

  testWidgets(
    'RegisterScreen validates name, email, password, and confirmation',
    (tester) async {
      await tester.pumpWidget(
        app(
          const RegisterScreen(),
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream<AppUser?>.value(null),
            ),
          ],
        ),
      );

      await tester.tap(find.text('Create Account'));
      await tester.pump();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter a password.'), findsOneWidget);
      expect(find.text('Please confirm your password.'), findsOneWidget);
    },
  );

  testWidgets('RegisterScreen password visibility toggles independently', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RegisterScreen()));

    final showButtons = find.byTooltip('Show password');
    expect(showButtons, findsNWidgets(2));
    await tester.tap(showButtons.first);
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets(
    'TodoApp redirects unauthenticated login and register navigation',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream<AppUser?>.value(null),
            ),
          ],
          child: const TodoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsOneWidget);

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  test('AuthController readableError maps unknown and auth errors', () {
    expect(
      AuthController.readableError(
        const AppAuthException('Network unavailable'),
      ),
      'Network unavailable',
    );
    expect(
      AuthController.readableError(Exception('unknown')),
      'Something went wrong. Please try again.',
    );
  });
}
