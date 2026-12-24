import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/models/app_user.dart';
import 'package:blueberry/providers/auth_provider.dart';
import 'package:blueberry/utils/validators.dart';

import 'helpers.dart';

// Owner: Mardon. Sign-in logic and the Login form validators.

void main() {
  group('login validators', () {
    test('email must be a @newuu.uz address', () {
      expect(validateNewuuEmail(''), isNotNull);
      expect(validateNewuuEmail('student@gmail.com'), isNotNull);
      expect(validateNewuuEmail('a b@newuu.uz'), isNotNull);
      expect(validateNewuuEmail('e.xushvaqtov@newuu.uz'), isNull);
      expect(validateNewuuEmail('  E.Xushvaqtov@NewUU.uz '), isNull);
    });

    test('password needs at least 6 characters', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword('12345'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });
  });

  group('authProvider', () {
    test('a sample email signs in as that sample user', () {
      final container = makeContainer();

      container
          .read(authProvider.notifier)
          .signIn(email: 'm.khayotov@newuu.uz', role: UserRole.professor);

      final user = container.read(authProvider);
      expect(user?.name, 'Muhammadali Khayotov');
      expect(user?.courseIds, ['SE202']);
    });

    test('any other email gets a name and the courses of its role', () {
      final container = makeContainer();

      container
          .read(authProvider.notifier)
          .signIn(email: 'd.karimova@newuu.uz', role: UserRole.student);

      final user = container.read(authProvider);
      expect(user?.name, 'D Karimova');
      expect(user?.courseIds, ['SE202', 'CS360', 'CS331', 'CS302', 'ECON1001']);
    });

    test('signOut clears the user', () {
      final container = makeContainer();
      final auth = container.read(authProvider.notifier);

      auth.signIn(email: 'e.xushvaqtov@newuu.uz', role: UserRole.student);
      auth.signOut();

      expect(container.read(authProvider), isNull);
    });
  });
}
