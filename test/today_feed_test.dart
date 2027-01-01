import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/providers/updates_provider.dart';
import 'package:blueberry/screens/course_detail_screen.dart';
import 'package:blueberry/screens/home_shell.dart';
import 'package:blueberry/screens/post_update_screen.dart';
import 'package:blueberry/screens/today_feed_screen.dart';

import 'helpers.dart';

// Owner: Istamjon.

void main() {
  testWidgets('student sees the date, the banner and the updates', (
    tester,
  ) async {
    await pumpScreen(tester, const TodayFeedScreen());

    expect(find.text('Today, Dec 14'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('EX'), findsOneWidget);
    expect(find.textContaining('to your classes today'), findsOneWidget);
    expect(find.text('→ MATH109'), findsOneWidget);
    expect(find.text('Moved to MATH109'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('the AI summary button sits above the classes', (tester) async {
    await pumpScreen(tester, const TodayFeedScreen());

    expect(find.text('Summarize today'), findsOneWidget);
  });

  testWidgets('tapping an update card shows its details', (tester) async {
    await pumpScreen(tester, const TodayFeedScreen());
    expect(find.text('NEW ROOM'), findsNothing);

    await tester.tap(find.text('Moved to MATH109'));
    await tester.pumpAndSettle();

    expect(find.text('NEW ROOM'), findsOneWidget);
    expect(find.text('BUILDING'), findsOneWidget);
  });

  testWidgets('tapping a course code opens Course detail', (tester) async {
    await pumpScreen(tester, const TodayFeedScreen());

    await tester.tap(find.text('CS360').last);
    await tester.pumpAndSettle();

    final screen = tester.widget<CourseDetailScreen>(
      find.byType(CourseDetailScreen),
    );
    expect(screen.courseId, 'CS360');
  });

  testWidgets('an error shows Retry, and Retry loads the feed', (tester) async {
    final repository = FlakyRepository();
    await pumpScreen(tester, const TodayFeedScreen(), repository: repository);
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(find.text('Today, Dec 14'), findsOneWidget);
  });

  testWidgets('professor sees who read each post', (tester) async {
    await pumpScreen(
      tester,
      const TodayFeedScreen(),
      user: SampleData.professor,
    );

    expect(find.text('Monday · Professor'), findsOneWidget);
    expect(find.text('Seen by 41 of 46 students'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('the update returned by Post update goes to the top', (
    tester,
  ) async {
    final container = await pumpScreen(
      tester,
      const TodayFeedScreen(),
      user: SampleData.professor,
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(PostUpdateScreen), findsOneWidget);

    final update = CourseUpdate(
      id: 'new',
      courseId: 'SE202',
      type: UpdateType.note,
      message: 'Office hours move to 16:00.',
      postedAt: testNow,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop(update);
    await tester.pumpAndSettle();

    expect(container.read(updatesProvider).requireValue.first.id, 'new');
    expect(find.text('Office hours move to 16:00.'), findsOneWidget);
    expect(find.text('Posted to SE202'), findsOneWidget);
  });

  testWidgets('"Posted to SE202" does not cover the + button', (tester) async {
    await pumpScreen(tester, const HomeShell(), user: SampleData.professor);
    final button = find.byType(FloatingActionButton);

    await tester.tap(button);
    await tester.pumpAndSettle();
    final update = CourseUpdate(
      id: 'new',
      courseId: 'SE202',
      type: UpdateType.note,
      message: 'Office hours move to 16:00.',
      postedAt: testNow,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop(update);
    await tester.pumpAndSettle();

    final message = find.ancestor(
      of: find.text('Posted to SE202'),
      matching: find.byType(Material),
    );
    expect(
      tester.getRect(message.first).overlaps(tester.getRect(button)),
      isFalse,
    );
  });
}
