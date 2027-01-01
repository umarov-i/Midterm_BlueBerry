import '../models/app_user.dart';
import '../models/course.dart';
import '../models/course_update.dart';
import '../models/room.dart';
import '../models/scheduled_class.dart';
import '../models/timetable_slot.dart';
import 'edupage_timetable.dart';

// Owner: Mardon.
// Sample campus data. The courses, rooms, students, professors and the
// timetable (edupage_timetable.dart) are real; seat and student counts and
// the updates are made up. The REST API server in backend/ serves it, and
// tests use it as fake data.

/// The real weekly timetable, with sample updates built around [now], so
/// the demo always has fresh posts and upcoming deadlines.
class SampleData {
  SampleData(DateTime now)
    : _now = now,
      _today = DateTime(now.year, now.month, now.day);

  final DateTime _now;

  final DateTime _today;

  /// Our courses: every student account takes all of them.
  static const _studentCourseIds = [
    'SE202',
    'CS360',
    'CS331',
    'CS302',
    'ECON1001',
  ];

  /// The student the tests sign in as.
  static const student = AppUser(
    id: 'e.xushvaqtov@newuu.uz',
    name: 'Elshod Xushvaqtov',
    email: 'e.xushvaqtov@newuu.uz',
    role: UserRole.student,
    courseIds: _studentCourseIds,
  );

  /// The professor the tests sign in as.
  static const professor = AppUser(
    id: 'm.khayotov@newuu.uz',
    name: 'Muhammadali Khayotov',
    email: 'm.khayotov@newuu.uz',
    role: UserRole.professor,
    courseIds: ['SE202'],
  );

  /// Everyone who can sign in: the team as students, and the professors.
  static const users = [
    student,
    AppUser(
      id: 'm.hazratov@newuu.uz',
      name: 'Mardon Hazratov',
      email: 'm.hazratov@newuu.uz',
      role: UserRole.student,
      courseIds: _studentCourseIds,
    ),
    AppUser(
      id: 'i.umarov@newuu.uz',
      name: 'Istamjon Umarov',
      email: 'i.umarov@newuu.uz',
      role: UserRole.student,
      courseIds: _studentCourseIds,
    ),
    AppUser(
      id: 'm.usmonov@newuu.uz',
      name: 'Muhammadasadxon Usmonov',
      email: 'm.usmonov@newuu.uz',
      role: UserRole.student,
      courseIds: _studentCourseIds,
    ),
    AppUser(
      id: 's.erkinov@newuu.uz',
      name: 'Sardor Erkinov',
      email: 's.erkinov@newuu.uz',
      role: UserRole.student,
      courseIds: _studentCourseIds,
    ),
    professor,
    AppUser(
      id: 'q.toshnazarov@newuu.uz',
      name: 'Qobiljon Toshnazarov',
      email: 'q.toshnazarov@newuu.uz',
      role: UserRole.professor,
      courseIds: ['CS360'],
    ),
  ];

  /// Our courses, then the courses of other groups that use the study rooms.
  static const courses = [
    Course(
      id: 'SE202',
      code: 'SE202',
      title: 'Mobile Programming',
      professorName: 'Muhammadali Khayotov',
      studentCount: 46,
    ),
    Course(
      id: 'CS360',
      code: 'CS360',
      title: 'Fundamentals of Software Engineering',
      professorName: 'Qobiljon Toshnazarov',
      studentCount: 30,
    ),
    Course(
      id: 'CS331',
      code: 'CS331',
      title: 'Introduction to Machine Learning',
      professorName: 'Arunava Roy',
      studentCount: 58,
    ),
    Course(
      id: 'CS302',
      code: 'CS302',
      title: 'Operating Systems',
      professorName: 'Robert Baumgartl',
      studentCount: 64,
    ),
    Course(
      id: 'ECON1001',
      code: 'ECON1001',
      title: 'Introduction to Economics',
      professorName: 'Eugenia Chernina',
      studentCount: 50,
    ),
    ...edupageCourses,
  ];

  /// The study rooms of the UCA and MATH buildings, shown in Free rooms. The
  /// seat counts are guesses.
  static const rooms = [
    Room(name: 'UCA204', building: 'UCA', seats: 40),
    Room(name: 'UCA205', building: 'UCA', seats: 40),
    Room(name: 'UCA209', building: 'UCA', seats: 40),
    Room(name: 'UCA214', building: 'UCA', seats: 40),
    Room(name: 'UCA215', building: 'UCA', seats: 40),
    Room(name: 'UCA219', building: 'UCA', seats: 40),
    Room(name: 'MATH104', building: 'MATH', seats: 30),
    Room(name: 'MATH105', building: 'MATH', seats: 30),
    Room(name: 'MATH106', building: 'MATH', seats: 30),
    Room(name: 'MATH107', building: 'MATH', seats: 30),
    Room(name: 'MATH108', building: 'MATH', seats: 30),
    Room(name: 'MATH109', building: 'MATH', seats: 30),
    Room(name: 'MATH110', building: 'MATH', seats: 30),
    Room(name: 'MATH204', building: 'MATH', seats: 30),
    Room(name: 'MATH205', building: 'MATH', seats: 30),
    Room(name: 'MATH206', building: 'MATH', seats: 30),
    Room(name: 'MATH207', building: 'MATH', seats: 30),
    Room(name: 'MATH208', building: 'MATH', seats: 30),
    Room(name: 'MATH209', building: 'MATH', seats: 30),
    Room(name: 'MATH210', building: 'MATH', seats: 30),
    Room(name: 'MATH304', building: 'MATH', seats: 30),
    Room(name: 'MATH305', building: 'MATH', seats: 30),
    Room(name: 'MATH306', building: 'MATH', seats: 30),
    Room(name: 'MATH307', building: 'MATH', seats: 30),
    Room(name: 'MATH308', building: 'MATH', seats: 30),
    Room(name: 'MATH309', building: 'MATH', seats: 30),
    Room(name: 'MATH310', building: 'MATH', seats: 30),
  ];

  /// Every weekly class from EduPage, Monday first.
  static final _timetable = List<TimetableSlot>.unmodifiable([
    for (final (courseId, room, weekday, start, end) in edupageClasses)
      TimetableSlot(
        courseId: courseId,
        room: room,
        building: buildingOf(room),
        weekday: weekday,
        startMinute: _minuteOf(start),
        endMinute: _minuteOf(end),
      ),
  ]);

  List<TimetableSlot> get timetable => _timetable;

  /// Newest first.
  List<CourseUpdate> get updates {
    final (cancelledDay, _) = _nextClass('SE202');
    final (movedDay, moved) = _nextClass('CS360');
    return [
      CourseUpdate(
        id: 'u2',
        courseId: 'CS360',
        type: UpdateType.roomChange,
        message: 'The projector in ${moved.room} is broken. Same time.',
        postedAt: _postedToday(7, 40, minutesAgo: 5),
        affectedDate: movedDay,
        newRoom: _freeRoomDuring(moved),
        seenCount: 24,
      ),
      CourseUpdate(
        id: 'u1',
        courseId: 'SE202',
        type: UpdateType.cancellation,
        message: 'No class this time. We will make it up next week.',
        postedAt: _postedToday(6, 17, minutesAgo: 30),
        affectedDate: cancelledDay,
        seenCount: 41,
      ),
      CourseUpdate(
        id: 'u3',
        courseId: 'CS331',
        type: UpdateType.deadline,
        message: 'Linear regression on the housing data. Submit on Hero Study.',
        postedAt: _at(-1, 18, 5),
        dueAt: _at(1, 23, 59),
        deadlineTitle: 'Problem set 4',
        seenCount: 44,
      ),
      CourseUpdate(
        id: 'u11',
        courseId: 'CS360',
        type: UpdateType.deadline,
        message: 'Write the requirements document for your team project.',
        postedAt: _at(-1, 10, 0),
        dueAt: _at(5, 23, 59),
        deadlineTitle: 'Assignment 2',
        seenCount: 12,
      ),
      CourseUpdate(
        id: 'u5',
        courseId: 'CS360',
        type: UpdateType.note,
        message: 'Bring laptops. The next session is hands-on.',
        postedAt: _at(-2, 16, 30),
        seenCount: 22,
      ),
      CourseUpdate(
        id: 'u8',
        courseId: 'CS331',
        type: UpdateType.deadline,
        message: 'Covers decision trees and k-nearest neighbors.',
        postedAt: _at(-2, 12, 0),
        dueAt: _at(8, 15, 0),
        deadlineTitle: 'Quiz 3',
        seenCount: 30,
      ),
      CourseUpdate(
        id: 'u7',
        courseId: 'SE202',
        type: UpdateType.deadline,
        message: 'Each team runs the app and explains its code.',
        postedAt: _at(-3, 9, 5),
        dueAt: _at(7, 10, 0),
        deadlineTitle: 'Midterm project demo',
        seenCount: 36,
      ),
      CourseUpdate(
        id: 'u4',
        courseId: 'SE202',
        type: UpdateType.deadline,
        message: 'Upload the APK and a short report.',
        postedAt: _at(-3, 9, 0),
        dueAt: _at(1, 18, 0),
        deadlineTitle: 'Lab 3 submission',
        seenCount: 38,
      ),
      CourseUpdate(
        id: 'u6',
        courseId: 'CS302',
        type: UpdateType.deadline,
        message: 'Process scheduling lab. Use the lab template, one per pair.',
        postedAt: _at(-4, 11, 0),
        dueAt: _at(3, 23, 59),
        deadlineTitle: 'Lab report 2',
        seenCount: 40,
      ),
      CourseUpdate(
        id: 'u9',
        courseId: 'SE202',
        type: UpdateType.roomChange,
        message: 'That day only. Back to the usual room the week after.',
        postedAt: _at(-8, 8, 30),
        affectedDate: _at(-7, 0, 0),
        newRoom: 'UCA205',
        seenCount: 44,
      ),
      CourseUpdate(
        id: 'u10',
        courseId: 'SE202',
        type: UpdateType.note,
        message: 'Midterm proposal format. Use the template from the first lecture, 6 pages at most.',
        postedAt: _at(-14, 14, 0),
        seenCount: 45,
      ),
    ];
  }

  /// A time [days] after today, e.g. _at(1, 18, 0) is tomorrow at 18:00.
  /// Today at [hour]:[minute], or [minutesAgo] before now if that time is
  /// still to come, so no update is posted in the future.
  DateTime _postedToday(int hour, int minute, {required int minutesAgo}) {
    final planned = _at(0, hour, minute);
    final recent = _now.subtract(Duration(minutes: minutesAgo));
    return planned.isAfter(recent) ? recent : planned;
  }

  DateTime _at(int days, int hour, int minute) {
    return DateTime(_today.year, _today.month, _today.day + days, hour, minute);
  }

  /// The day of [courseId]'s next class, today or later, and its first class
  /// that day.
  (DateTime, TimetableSlot) _nextClass(String courseId) {
    for (var days = 0; days < 7; days++) {
      final day = _at(days, 0, 0);
      for (final slot in _timetable) {
        if (slot.courseId == courseId && slot.isOnDay(day)) return (day, slot);
      }
    }
    throw StateError('$courseId has no classes');
  }

  /// The first study room with no class while [slot] runs.
  static String _freeRoomDuring(TimetableSlot slot) {
    for (final room in rooms) {
      final busy = _timetable.any(
        (other) =>
            other.room == room.name &&
            other.weekday == slot.weekday &&
            other.startMinute < slot.endMinute &&
            other.endMinute > slot.startMinute,
      );
      if (!busy) return room.name;
    }
    return slot.room;
  }

  /// '13:30' -> 810.
  static int _minuteOf(String time) {
    final [hour, minute] = time.split(':').map(int.parse).toList();
    return hour * 60 + minute;
  }
}
