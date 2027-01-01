import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/campus_repository.dart';
import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';

void main() {
  // Monday 10:40.
  final now = DateTime(2026, 12, 14, 10, 40);
  final data = SampleData(now);
  final courseIds = SampleData.courses.map((course) => course.id).toSet();
  final roomNames = SampleData.rooms.map((room) => room.name).toSet();

  test('every slot and update points to a known course', () {
    for (final slot in data.timetable) {
      expect(courseIds, contains(slot.courseId));
      // Only our own lectures are outside the study rooms.
      if (!roomNames.contains(slot.room)) {
        expect(SampleData.student.courseIds, contains(slot.courseId));
      }
    }
    for (final update in data.updates) {
      expect(courseIds, contains(update.courseId));
    }
    for (final user in SampleData.users) {
      expect(courseIds, containsAll(user.courseIds));
    }
  });

  test("the timetable has Monday's classes from EduPage", () {
    final today = data.timetable.where((slot) => slot.isOnDay(now));
    expect(today.map((slot) => slot.courseId), contains('CS360'));
    expect(today.length, 100);
  });

  test('updates are newest first', () {
    final posted = data.updates.map((update) => update.postedAt).toList();
    for (var i = 1; i < posted.length; i++) {
      expect(posted[i].isAfter(posted[i - 1]), isFalse);
    }
  });

  test('SampleCampusRepository puts a posted update first', () async {
    final repository = SampleCampusRepository(now);
    final update = CourseUpdate(
      id: 'new',
      courseId: 'CS301',
      type: UpdateType.note,
      message: 'Hello.',
      postedAt: now,
    );

    await repository.postUpdate(update);
    final updates = await repository.fetchUpdates();

    expect(updates.first.id, 'new');
    expect(updates.length, data.updates.length + 1);
  });

  test('no update is posted in the future, even early in the morning', () {
    final early = DateTime(2026, 12, 14, 0, 10);
    final posted = [
      for (final update in SampleData(early).updates) update.postedAt,
    ];

    for (var i = 0; i < posted.length; i++) {
      expect(posted[i].isAfter(early), isFalse);
      if (i > 0) expect(posted[i].isAfter(posted[i - 1]), isFalse);
    }
  });
}
