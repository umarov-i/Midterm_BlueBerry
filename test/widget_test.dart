import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/app.dart';
import 'package:blueberry/models/app_user.dart';
import 'package:blueberry/providers/auth_provider.dart';
import 'package:blueberry/screens/course_detail_screen.dart';
import 'package:blueberry/screens/home_shell.dart';
import 'package:blueberry/screens/login_screen.dart';
import 'package:blueberry/screens/post_update_screen.dart';
import 'package:blueberry/screens/room_schedule_screen.dart';

import 'helpers.dart';

// Owner: Mardon. Sign-in and navigation through the whole app.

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

  testWidgets('invalid form shows errors and stays on Login', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('emailField')), 'me@gmail.com');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Use your @newuu.uz email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('student signs in, sees 3 tabs and no + button', (tester) async {
    await pumpApp(tester);
    await signInThroughForm(tester, asProfessor: false);

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.byType(FloatingActionButton), findsNothing);

    final user = containerOf(tester).read(authProvider);
    expect(user?.email, 'e.xushvaqtov@newuu.uz');
    expect(user?.role, UserRole.student);
  });

  testWidgets('professor gets the + button, which opens Post update', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInThroughForm(tester, asProfessor: true);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(PostUpdateScreen), findsOneWidget);
  });

  testWidgets('routes pass their argument to the screen', (tester) async {
    await pumpApp(tester);
    await signInThroughForm(tester, asProfessor: false);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.pushNamed(AppRoutes.course, arguments: 'CS301');
    await tester.pumpAndSettle();
    final course = tester.widget<CourseDetailScreen>(
      find.byType(CourseDetailScreen),
    );
    expect(course.courseId, 'CS301');

    navigator.pop();
    await tester.pumpAndSettle();
    navigator.pushNamed(AppRoutes.room, arguments: 'B-204');
    await tester.pumpAndSettle();
    final room = tester.widget<RoomScheduleScreen>(
      find.byType(RoomScheduleScreen),
    );
    expect(room.room, 'B-204');
  });
}
