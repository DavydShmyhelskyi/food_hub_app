import 'package:flutter_test/flutter_test.dart';

// Pure validation functions matching what the forms use
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required';
  if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(value.trim())) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'This field is required';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) return 'This field is required';
  if (value != password) return 'Passwords do not match';
  return null;
}

String? validateRequired(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required';
  return null;
}

void main() {
  group('Email validation', () {
    test('returns error for empty email', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail(null), isNotNull);
    });

    test('returns error for invalid email', () {
      expect(validateEmail('notanemail'), isNotNull);
      expect(validateEmail('missing@domain'), isNotNull);
      expect(validateEmail('@nodomain.com'), isNotNull);
    });

    test('returns null for valid email', () {
      expect(validateEmail('user@example.com'), isNull);
      expect(validateEmail('test.user@mail.co'), isNull);
    });
  });

  group('Password validation', () {
    test('returns error for empty password', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword(null), isNotNull);
    });

    test('returns error for password shorter than 6 chars', () {
      expect(validatePassword('abc'), isNotNull);
      expect(validatePassword('12345'), isNotNull);
    });

    test('returns null for valid password', () {
      expect(validatePassword('password123'), isNull);
      expect(validatePassword('123456'), isNull);
    });
  });

  group('Confirm password validation', () {
    test('returns error when passwords do not match', () {
      expect(validateConfirmPassword('different', 'password'), isNotNull);
    });

    test('returns null when passwords match', () {
      expect(validateConfirmPassword('same', 'same'), isNull);
    });
  });

  group('Required field validation', () {
    test('returns error for empty or whitespace', () {
      expect(validateRequired(''), isNotNull);
      expect(validateRequired('   '), isNotNull);
      expect(validateRequired(null), isNotNull);
    });

    test('returns null for non-empty value', () {
      expect(validateRequired('John'), isNull);
    });
  });
}
