import 'package:flutter_test/flutter_test.dart';
import 'package:survey_person_login_page/utils/auth_service.dart';

void main() {
  group('AuthService Tests', () {
    test('currentUserEmail returns null when not signed in', () {
      expect(AuthService.currentUserEmail, isNull);
    });

    test('currentUserId returns null when not signed in', () {
      expect(AuthService.currentUserId, isNull);
    });

    test('isSignedIn returns false when not authenticated', () {
      expect(AuthService.isSignedIn, isFalse);
    });

    test('signInWithEmail throws exception with invalid email format', () async {
      expect(
        () async => await AuthService.signInWithEmail('invalid-email', 'password'),
        throwsException,
      );
    });

    test('signInWithEmail throws exception with empty credentials', () async {
      expect(
        () async => await AuthService.signInWithEmail('', ''),
        throwsException,
      );
    });
  });
}