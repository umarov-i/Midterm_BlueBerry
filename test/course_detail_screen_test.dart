import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/providers/updates_provider.dart';
import 'package:blueberry/screens/course_detail_screen.dart';

import 'helpers.dart';

// Owner: Istamjon.

void main() {
  testWidgets('shows the course header and the Updates tab', (tester) async {
    await pumpScreen(tester, const CourseDetailScreen(courseId: 'SE202'));

    expect(find.text('Mobile Programming'), findsOneWidget);
    expect(find.text('Prof. Muhammadali Khayotov'), findsOneWidget);
    expect(find.text('Tue, Thu · 08:30–10:30'), findsOneWidget);
    expect(find.text('Updates  5'), findsOneWidget);
    expect(find.text('Class cancelled'), findsOneWidget);
  });

  testWidgets('the Deadlines tab lists upcoming deadlines', (tester) async {
    await pumpScreen(tester, const CourseDetailScreen(courseId: 'SE202'));

    await tester.tap(find.text('Deadlines  2'));
    await tester.pumpAndSettle();

    expect(find.text('Lab 3 submission'), findsOneWidget);
    expect(find.text('Midterm project demo'), findsOneWidget);
    expect(find.text('1 day left'), findsOneWidget);
  });

  testWidgets('a new post shows up at the top of Updates', (tester) async {
    final container = await pumpScreen(
      tester,
      const CourseDetailScreen(courseId: 'SE202'),
    );

    await container
        .read(updatesProvider.notifier)
        .add(
          CourseUpdate(
            id: 'new',
            courseId: 'SE202',
            type: UpdateType.roomChange,
            message: 'Same time.',
            postedAt: testNow,
            affectedDate: testNow,
            newRoom: 'C-118',
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Updates  6'), findsOneWidget);
    expect(find.text('Moved to C-118'), findsOneWidget);
  });

  testWidgets('a course with nothing posted shows the empty states', (
    tester,
  ) async {
    await pumpScreen(tester, const CourseDetailScreen(courseId: 'BIO120'));

    expect(find.text('No updates yet'), findsOneWidget);
    await tester.tap(find.text('Deadlines  0'));
    await tester.pumpAndSettle();
    expect(find.text('No deadlines'), findsOneWidget);
  });

  testWidgets('an error shows Retry, and Retry loads the course', (
    tester,
  ) async {
    final repository = FlakyRepository();
    await pumpScreen(
      tester,
      const CourseDetailScreen(courseId: 'SE202'),
      repository: repository,
    );
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Mobile Programming'), findsOneWidget);
  });
}