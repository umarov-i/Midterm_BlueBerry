import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/app.dart';
import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';

import 'helpers.dart';

// Owner: Elshod.

void main() {
  group('Post update form', () {
    /// Opens Post update from a button, like the Today feed does, and
    /// returns a function that gives what the screen closed with.
    Future<Object? Function()> openForm(WidgetTester tester) async {
      Object? result;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.pushNamed(context, AppRoutes.post);
              },
              child: const Text('Open form'),
            ),
          ),
        ),
        user: SampleData.professor,
      );
      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      return () => result;
    }

    testWidgets("shows the professor's first course and its students", (
      tester,
    ) async {
      await openForm(tester);

      expect(find.text('SE202 · Mobile Programming'), findsOneWidget);
      expect(find.text('Post to 46 students'), findsOneWidget);
      expect(find.text('Room change'), findsOneWidget);
    });

    testWidgets('an empty form shows errors and does not close', (
      tester,
    ) async {
      final result = await openForm(tester);

      await tester.ensureVisible(find.text('Post to 46 students'));
      await tester.tap(find.text('Post to 46 students'));
      await tester.pump();

      expect(find.text('Enter the new room'), findsOneWidget);
      expect(find.text('Write a short message'), findsOneWidget);
      expect(find.text('New update'), findsOneWidget);
      expect(result(), isNull);
    });

    testWidgets('a valid room change closes with the new update', (
      tester,
    ) async {
      final result = await openForm(tester);

      await tester.enterText(find.byKey(const Key('roomField')), 'uca205');
      await tester.enterText(
        find.byKey(const Key('messageField')),
        'Same time.',
      );
      await tester.ensureVisible(find.text('Post to 46 students'));
      await tester.tap(find.text('Post to 46 students'));
      await tester.pumpAndSettle();

      final update = result() as CourseUpdate;
      expect(update.courseId, 'SE202');
      expect(update.type, UpdateType.roomChange);
      expect(update.newRoom, 'UCA205');
      expect(update.affectsDay(testNow), isTrue);
      expect(find.text('New update'), findsNothing);
    });

    testWidgets('picking Deadline asks for a title instead of a room', (
      tester,
    ) async {
      final result = await openForm(tester);

      await tester.tap(find.text('Deadline'));
      await tester.pump();
      expect(find.byKey(const Key('roomField')), findsNothing);

      await tester.enterText(find.byKey(const Key('titleField')), 'Lab 4');
      await tester.enterText(
        find.byKey(const Key('messageField')),
        'Upload the APK.',
      );
      await tester.ensureVisible(find.text('Post to 46 students'));
      await tester.tap(find.text('Post to 46 students'));
      await tester.pumpAndSettle();

      final update = result() as CourseUpdate;
      expect(update.type, UpdateType.deadline);
      expect(update.deadlineTitle, 'Lab 4');
      expect(update.dueAt, DateTime(2026, 12, 14, 23, 59));
    });
  });
}