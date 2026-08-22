import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';

void main() {
  group('AuthService (Auth Module State)', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    test('initial state is unauthenticated with null email', () {
      expect(authService.isAuthenticated, isFalse);
      expect(authService.currentUserEmail, isNull);
    });

    test('login sets user email, sets isAuthenticated to true, and notifies listeners', () async {
      int notifications = 0;
      authService.addListener(() => notifications++);

      final success = await authService.login('lead@architect.dev', 'securePass123');

      expect(success, isTrue);
      expect(authService.isAuthenticated, isTrue);
      expect(authService.currentUserEmail, equals('lead@architect.dev'));
      expect(notifications, equals(1));
    });

    test('login with empty email uses default developer email', () async {
      final success = await authService.login('', 'anyPass');

      expect(success, isTrue);
      expect(authService.isAuthenticated, isTrue);
      expect(authService.currentUserEmail, equals('developer@flutter.dev'));
    });

    test('logout resets user email to null and sets isAuthenticated to false', () async {
      await authService.login('user@domain.com', 'pass');
      expect(authService.isAuthenticated, isTrue);

      int notifications = 0;
      authService.addListener(() => notifications++);

      authService.logout();

      expect(authService.isAuthenticated, isFalse);
      expect(authService.currentUserEmail, isNull);
      expect(notifications, equals(1));
    });
  });
}
