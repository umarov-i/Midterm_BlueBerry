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

    expect(courses['CS301']?.title, 'Mobile Programming');
    expect(courses['NOPE'], isNull);
  });

  test('todayScheduleProvider applies today\'s changes', () async {
    final container = makeContainer();

    final classes = await container.read(todayScheduleProvider.future);
    final cs301 = classes.firstWhere((c) => c.courseId == 'CS301');
    final phys110 = classes.firstWhere((c) => c.courseId == 'PHYS110');
    final cs210 = classes.firstWhere((c) => c.courseId == 'CS210');

    expect(cs301.isCancelled, isTrue);
    expect(phys110.isMoved, isTrue);
    expect(phys110.room, 'B-204');
    expect(phys110.building, 'B');
    expect(cs210.change, isNull);
    expect(cs210.room, 'A-101');
  });

  test('scheduleForDay sorts by start time and skips other days', () {
    final data = SampleData(testNow);
    final tomorrow = testNow.add(const Duration(days: 1));

    final today = scheduleForDay(testNow, data.timetable, data.updates);
    final empty = scheduleForDay(tomorrow, data.timetable, data.updates);

    expect(today.first.courseId, 'ENG105');
    expect(today.last.courseId, 'MATH201');
    expect(empty, isEmpty);
  });
}
