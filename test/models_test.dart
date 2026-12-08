import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/models/app_user.dart';
import 'package:blueberry/models/course.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/models/room.dart';
import 'package:blueberry/models/timetable_slot.dart';

void main() {
  group('TimetableSlot.isBusyAt', () {
    // Thursday 10:00–11:20.
    const slot = TimetableSlot(
      courseId: 'CS301',
      room: 'A-101',
      building: 'A',
      weekday: DateTime.thursday,
      startMinute: 600,
      endMinute: 680,
    );
    final thursday = DateTime(2026, 12, 17);

    test('busy from the start up to the end', () {
      expect(slot.isBusyAt(thursday.add(const Duration(hours: 10))), isTrue);
      expect(
        slot.isBusyAt(thursday.add(const Duration(hours: 11, minutes: 19))),
        isTrue,
      );
    });

    test('free before the start and from the end on', () {
      expect(
        slot.isBusyAt(thursday.add(const Duration(hours: 9, minutes: 59))),
        isFalse,
      );
      expect(
        slot.isBusyAt(thursday.add(const Duration(hours: 11, minutes: 20))),
        isFalse,
      );
    });

    test('free on other weekdays', () {
      final wednesday = DateTime(2026, 12, 16, 10, 30);
      expect(slot.isBusyAt(wednesday), isFalse);
    });
  });

  group('CourseUpdate', () {
    test('headline depends on the type', () {
      final posted = DateTime(2026, 12, 14, 7, 40);
      final roomChange = CourseUpdate(
        id: '1',
        courseId: 'PHYS110',
        type: UpdateType.roomChange,
        message: 'Same time.',
        postedAt: posted,
        newRoom: 'B-204',
      );
      final note = CourseUpdate(
        id: '2',
        courseId: 'CS210',
        type: UpdateType.note,
        message: 'Bring laptops. The next session is hands-on.',
        postedAt: posted,
      );

      expect(roomChange.headline, 'Moved to B-204');
      expect(roomChange.details, 'Same time.');
      expect(note.headline, 'Bring laptops.');
      expect(note.details, 'The next session is hands-on.');
    });

    test('affectsDay compares the calendar date only', () {
      final update = CourseUpdate(
        id: '1',
        courseId: 'CS301',
        type: UpdateType.cancellation,
        message: 'Postponed.',
        postedAt: DateTime(2026, 12, 14, 6, 17),
        affectedDate: DateTime(2026, 12, 14),
      );

      expect(update.affectsDay(DateTime(2026, 12, 14, 15, 0)), isTrue);
      expect(update.affectsDay(DateTime(2026, 12, 15)), isFalse);
    });

    test('JSON round trip keeps every field, including nulls', () {
      final update = CourseUpdate(
        id: 'u7',
        courseId: 'CS301',
        type: UpdateType.deadline,
        message: 'Upload the APK.',
        postedAt: DateTime(2026, 12, 11, 9, 0),
        dueAt: DateTime(2026, 12, 15, 18, 0),
        deadlineTitle: 'Lab 3 submission',
        seenCount: 38,
      );

      final copy = CourseUpdate.fromJson(update.toJson());

      expect(copy.toJson(), update.toJson());
      expect(copy.type, UpdateType.deadline);
      expect(copy.newRoom, isNull);
      expect(copy.affectedDate, isNull);
    });
  });

  test('AppUser, Course, Room and TimetableSlot survive a JSON round trip', () {
    const user = AppUser(
      id: 'a.karimov@newuu.uz',
      name: 'Akmal Karimov',
      email: 'a.karimov@newuu.uz',
      role: UserRole.professor,
      courseIds: ['CS301', 'CS210'],
    );
    const course = Course(
      id: 'CS301',
      code: 'CS301',
      title: 'Mobile Programming',
      professorName: 'Prof. Akmal Karimov',
      studentCount: 46,
    );
    const room = Room(name: 'B-204', building: 'B', seats: 40);
    const slot = TimetableSlot(
      courseId: 'CS301',
      room: 'A-101',
      building: 'A',
      weekday: 2,
      startMinute: 600,
      endMinute: 680,
    );

    expect(AppUser.fromJson(user.toJson()).toJson(), user.toJson());
    expect(Course.fromJson(course.toJson()).toJson(), course.toJson());
    expect(Room.fromJson(room.toJson()).toJson(), room.toJson());
    expect(TimetableSlot.fromJson(slot.toJson()).toJson(), slot.toJson());
    expect(user.initials, 'AK');
    expect(user.isProfessor, isTrue);
  });
}
