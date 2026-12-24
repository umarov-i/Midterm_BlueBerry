import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/providers/courses_provider.dart';
import 'package:blueberry/providers/schedule_provider.dart';
import 'package:blueberry/providers/updates_provider.dart';

import 'helpers.dart';

// Owner: Mardon.

void main() {
  test('updatesProvider loads every update, newest first', () async {
    final container = makeContainer();

    final updates = await container.read(updatesProvider.future);

    expect(updates.length, SampleData(testNow).updates.length);
    expect(updates.first.id, 'u2');
  });

  test('add() puts the new update at the top', () async {
    final container = makeContainer();
    await container.read(updatesProvider.future);
    final update = CourseUpdate(
      id: 'new',
      courseId: 'CS301',
      type: UpdateType.note,
      message: 'Quiz moved to Friday.',
      postedAt: testNow,
    );

    await container.read(updatesProvider.notifier).add(update);

    final updates = container.read(updatesProvider).requireValue;
    expect(updates.first.id, 'new');
  });

  test('coursesByIdProvider finds a course by its id', () async {
    final container = makeContainer();

    final courses = await container.read(coursesByIdProvider.future);

    expect(courses['SE202']?.title, 'Mobile Programming');
    expect(courses['NOPE'], isNull);
  });

  test('todayScheduleProvider applies today\'s changes', () async {
    final container = makeContainer();

    final classes = await container.read(todayScheduleProvider.future);
    final cs360 = classes.firstWhere((c) => c.courseId == 'CS360');
    final econ = classes.firstWhere((c) => c.courseId == 'ECON1001');

    expect(cs360.isMoved, isTrue);
    expect(cs360.room, 'MATH109');
    expect(cs360.building, 'MATH');
    expect(econ.change, isNull);
    expect(econ.room, 'MATH105');
  });

  test('scheduleForDay sorts by start time and skips other days', () {
    final data = SampleData(testNow);
    final tomorrow = testNow.add(const Duration(days: 1));
    final sunday = testNow.add(const Duration(days: 6));

    final today = scheduleForDay(testNow, data.timetable, data.updates);
    final tuesday = scheduleForDay(tomorrow, data.timetable, data.updates);
    final empty = scheduleForDay(sunday, data.timetable, data.updates);

    expect(today.length, 100);
    for (var i = 1; i < today.length; i++) {
      expect(
        today[i].startMinute,
        greaterThanOrEqualTo(today[i - 1].startMinute),
      );
    }
    // Tomorrow's Mobile Programming class is cancelled.
    final se202 = tuesday.firstWhere((c) => c.courseId == 'SE202');
    expect(se202.isCancelled, isTrue);
    expect(empty, isEmpty);
  });
}
