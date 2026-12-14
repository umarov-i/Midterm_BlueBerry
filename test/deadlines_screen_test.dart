import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/screens/course_detail_screen.dart';
import 'package:blueberry/screens/deadlines_screen.dart';

import 'helpers.dart';

// Owner: Asadxon.

void main() {
  testWidgets("shows a chip for All and each of the student's courses", (
    tester,
  ) async {
    await pumpScreen(tester, const DeadlinesScreen());

    expect(find.byType(FilterChip), findsNWidgets(4));
    expect(find.text('5 upcoming · soonest first'), findsOneWidget);
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('Lab 3 submission'), findsOneWidget);
  });

  testWidgets('a course chip shows only that course', (tester) async {
    await pumpScreen(tester, const DeadlinesScreen());

    await tester.tap(find.widgetWithText(FilterChip, 'MATH201'));
    await tester.pumpAndSettle();

    expect(find.text('2 upcoming · soonest first'), findsOneWidget);
    expect(find.text('Problem set 4'), findsOneWidget);
    expect(find.text('Lab 3 submission'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Lab 3 submission'), findsOneWidget);
  });

  testWidgets('professor sees deadlines of the courses they teach', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const DeadlinesScreen(),
      user: SampleData.professor,
    );

    expect(find.byType(FilterChip), findsNWidgets(3));
    expect(find.text('Assignment 2'), findsOneWidget);
    expect(find.text('Problem set 4'), findsNothing);
  });

  testWidgets('tapping a deadline opens its course', (tester) async {
    await pumpScreen(tester, const DeadlinesScreen());

    await tester.tap(find.text('Lab report 2'));
    await tester.pumpAndSettle();

    final screen = tester.widget<CourseDetailScreen>(
      find.byType(CourseDetailScreen),
    );
    expect(screen.courseId, 'PHYS110');
  });

  testWidgets('an error shows Retry, and Retry loads the list', (tester) async {
    final repository = FlakyRepository();
    await pumpScreen(tester, const DeadlinesScreen(), repository: repository);
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Lab 3 submission'), findsOneWidget);
  });
}
