import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/app.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';

void main() {
  testWidgets(
    'TodoApp renders splash screen with muted rose theme while auth is loading',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => const Stream<AppUser?>.empty(),
            ),
          ],
          child: const TodoApp(),
        ),
      );
      await tester.pump();

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.appTagline), findsOneWidget);

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme?.useMaterial3, isTrue);
      expect(materialApp.theme?.colorScheme.primary, AppColors.primary);
      expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.background);
    },
  );

  testWidgets('TodoApp redirects unauthenticated users to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream<AppUser?>.value(null)),
        ],
        child: const TodoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
