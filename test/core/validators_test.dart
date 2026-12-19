import 'package:flutter_test/flutter_test.dart';
import 'package:todo/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validateName handles empty, short, valid, and long names', () {
      expect(Validators.validateName(null), 'Please enter your name.');
      expect(Validators.validateName('  '), 'Please enter your name.');
      expect(
        Validators.validateName('A'),
        'Name must be at least 2 characters.',
      );
      expect(Validators.validateName('Alex Morgan'), isNull);
      expect(
        Validators.validateName('A' * 101),
        'Name must be 100 characters or fewer.',
      );
    });

    test('validateEmail handles empty, malformed, and valid values', () {
      expect(Validators.validateEmail(''), 'Please enter your email address.');
      expect(
        Validators.validateEmail('not-an-email'),
        'Please enter a valid email address.',
      );
      expect(Validators.validateEmail(' worker@example.com '), isNull);
    });

    test('validatePassword requires at least eight characters', () {
      expect(Validators.validatePassword(''), 'Please enter a password.');
      expect(
        Validators.validatePassword('short'),
        'Password must be at least 8 characters.',
      );
      expect(Validators.validatePassword('password1'), isNull);
    });

    test('validateConfirmPassword requires confirmation and equality', () {
      expect(
        Validators.validateConfirmPassword('', 'password1'),
        'Please confirm your password.',
      );
      expect(
        Validators.validateConfirmPassword('password2', 'password1'),
        'Passwords do not match.',
      );
      expect(
        Validators.validateConfirmPassword('password1', 'password1'),
        isNull,
      );
    });

    test('validateTaskTitle handles whitespace and length limits', () {
      expect(Validators.validateTaskTitle('   '), 'Please enter a task title.');
      expect(
        Validators.validateTaskTitle('A' * 201),
        'Title must be 200 characters or fewer.',
      );
      expect(Validators.validateTaskTitle('Deliver package'), isNull);
    });
  });
}
