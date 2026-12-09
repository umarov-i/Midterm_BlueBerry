import '../models/app_user.dart';
import '../models/course.dart';
import '../models/course_update.dart';
import '../models/room.dart';
import '../models/timetable_slot.dart';

// Owner: Mardon.
// Sample campus data that matches the Figma frames. The REST API server in
// backend/ serves it, and tests use it as fake data.

/// Builds the sample timetable and updates around [now], so the demo always
/// has classes today and upcoming deadlines, whatever day it runs.
class SampleData {
  SampleData(DateTime now) : _today = DateTime(now.year, now.month, now.day);

  final DateTime _today;

  static const student = AppUser(
    id: 'e.xushvaqtov@newuu.uz',
    name: 'Elshod Xushvaqtov',
    email: 'e.xushvaqtov@newuu.uz',
    role: UserRole.student,
    courseIds: ['CS301', 'MATH201', 'PHYS110'],
  );

  static const professor = AppUser(
    id: 'a.karimov@newuu.uz',
    name: 'Akmal Karimov',
    email: 'a.karimov@newuu.uz',
    role: UserRole.professor,
    courseIds: ['CS301', 'CS210'],
  );

  static const users = [student, professor];

  static const courses = [
    Course(
      id: 'CS301',
      code: 'CS301',
      title: 'Mobile Programming',
      professorName: 'Akmal Karimov',
      studentCount: 46,
    ),
    Course(
      id: 'CS210',
      code: 'CS210',
      title: 'Data Structures',
      professorName: 'Akmal Karimov',
      studentCount: 30,
    ),
    Course(
      id: 'MATH201',
      code: 'MATH201',
      title: 'Linear Algebra',
      professorName: 'Nodira Aliyeva',
      studentCount: 58,
    ),
    Course(
      id: 'PHYS110',
      code: 'PHYS110',
      title: 'Physics I',
      professorName: 'Bekzod Tursunov',
      studentCount: 64,
    ),
    Course(
      id: 'ENG105',
      code: 'ENG105',
      title: 'Academic English',
      professorName: 'Dilnoza Usmonova',
      studentCount: 25,
    ),
    Course(
      id: 'HIST110',
      code: 'HIST110',
      title: 'History of Uzbekistan',
      professorName: 'Jamshid Rasulov',
      studentCount: 40,
    ),
    Course(
      id: 'ECON101',
      code: 'ECON101',
      title: 'Microeconomics',
      professorName: 'Sevara Nazarova',
      studentCount: 50,
    ),
    Course(
      id: 'STAT202',
      code: 'STAT202',
      title: 'Statistics',
      professorName: 'Otabek Yuldashev',
      studentCount: 35,
    ),
    Course(
      id: 'CHEM101',
      code: 'CHEM101',
      title: 'General Chemistry',
      professorName: 'Malika Saidova',
      studentCount: 20,
    ),
    Course(
      id: 'BIO120',
      code: 'BIO120',
      title: 'Cell Biology',
      professorName: 'Rustam Hakimov',
      studentCount: 28,
    ),
  ];

  static const rooms = [
    Room(name: 'A-101', building: 'A', seats: 60),
    Room(name: 'A-212', building: 'A', seats: 24),
    Room(name: 'B-110', building: 'B', seats: 35),
    Room(name: 'B-204', building: 'B', seats: 40),
    Room(name: 'C-118', building: 'C', seats: 20),
    Room(name: 'C-305', building: 'C', seats: 30),
  ];

  /// Today's weekday, and the weekday two days later. The main courses meet
  /// on both, the other courses only today.
  int get _dayA => _today.weekday;
  int get _dayB => (_today.weekday + 1) % 7 + 1;

  List<TimetableSlot> get timetable {
    return [
      _slot('ENG105', 'B-204', _dayA, 9, 0, 10, 20),
      _slot('CS301', 'A-101', _dayA, 10, 0, 11, 20),
      _slot('ECON101', 'B-110', _dayA, 11, 0, 12, 20),
      _slot('CHEM101', 'C-118', _dayA, 11, 15, 12, 35),
      _slot('STAT202', 'A-212', _dayA, 12, 0, 13, 20),
      _slot('BIO120', 'C-305', _dayA, 12, 30, 13, 50),
      _slot('PHYS110', 'A-101', _dayA, 13, 0, 14, 20),
      _slot('CS210', 'A-101', _dayA, 14, 30, 15, 50),
      _slot('HIST110', 'B-204', _dayA, 14, 30, 15, 50),
      _slot('MATH201', 'C-305', _dayA, 15, 0, 16, 20),
      _slot('ENG105', 'B-204', _dayB, 9, 0, 10, 20),
      _slot('CS301', 'A-101', _dayB, 10, 0, 11, 20),
      _slot('PHYS110', 'A-101', _dayB, 13, 0, 14, 20),
      _slot('CS210', 'A-101', _dayB, 14, 30, 15, 50),
      _slot('MATH201', 'C-305', _dayB, 15, 0, 16, 20),
    ];
  }

  /// Newest first.
  List<CourseUpdate> get updates {
    return [
      CourseUpdate(
        id: 'u2',
        courseId: 'PHYS110',
        type: UpdateType.roomChange,
        message: 'Projector in A-101 is broken. Same time.',
        postedAt: _at(0, 7, 40),
        affectedDate: _at(0, 0, 0),
        newRoom: 'B-204',
        seenCount: 51,
      ),
      CourseUpdate(
        id: 'u1',
        courseId: 'CS301',
        type: UpdateType.cancellation,
        message: "Today's 10:00 lecture is postponed to Monday.",
        postedAt: _at(0, 6, 17),
        affectedDate: _at(0, 0, 0),
        seenCount: 41,
      ),
      CourseUpdate(
        id: 'u3',
        courseId: 'MATH201',
        type: UpdateType.deadline,
        message: 'Problems 1 to 12 from chapter 4. Submit on Hero Study.',
        postedAt: _at(-1, 18, 5),
        dueAt: _at(1, 23, 59),
        deadlineTitle: 'Problem set 4',
        seenCount: 44,
      ),
      CourseUpdate(
        id: 'u11',
        courseId: 'CS210',
        type: UpdateType.deadline,
        message: 'Implement a hash map with chaining.',
        postedAt: _at(-1, 10, 0),
        dueAt: _at(5, 23, 59),
        deadlineTitle: 'Assignment 2',
        seenCount: 12,
      ),
      CourseUpdate(
        id: 'u5',
        courseId: 'CS210',
        type: UpdateType.note,
        message: 'Bring laptops. The next session is hands-on.',
        postedAt: _at(-2, 16, 30),
        seenCount: 22,
      ),
      CourseUpdate(
        id: 'u8',
        courseId: 'MATH201',
        type: UpdateType.deadline,
        message: 'Covers eigenvalues and eigenvectors.',
        postedAt: _at(-2, 12, 0),
        dueAt: _at(8, 15, 0),
        deadlineTitle: 'Quiz 3',
        seenCount: 30,
      ),
      CourseUpdate(
        id: 'u7',
        courseId: 'CS301',
        type: UpdateType.deadline,
        message: 'Each team runs the app and explains its code.',
        postedAt: _at(-3, 9, 5),
        dueAt: _at(7, 10, 0),
        deadlineTitle: 'Midterm project demo',
        seenCount: 36,
      ),
      CourseUpdate(
        id: 'u4',
        courseId: 'CS301',
        type: UpdateType.deadline,
        message: 'Upload the APK and a short report.',
        postedAt: _at(-3, 9, 0),
        dueAt: _at(1, 18, 0),
        deadlineTitle: 'Lab 3 submission',
        seenCount: 38,
      ),
      CourseUpdate(
        id: 'u6',
        courseId: 'PHYS110',
        type: UpdateType.deadline,
        message: 'Use the lab template. One report per pair.',
        postedAt: _at(-4, 11, 0),
        dueAt: _at(3, 23, 59),
        deadlineTitle: 'Lab report 2',
        seenCount: 40,
      ),
      CourseUpdate(
        id: 'u9',
        courseId: 'CS301',
        type: UpdateType.roomChange,
        message: 'That day only. Back to A-101 the week after.',
        postedAt: _at(-8, 8, 30),
        affectedDate: _at(-7, 0, 0),
        newRoom: 'B-110',
        seenCount: 44,
      ),
      CourseUpdate(
        id: 'u10',
        courseId: 'CS301',
        type: UpdateType.note,
        message: 'Midterm proposal format. Use the template from the first lecture, 6 pages at most.',
        postedAt: _at(-14, 14, 0),
        seenCount: 45,
      ),
    ];
  }

  /// A time [days] after today, e.g. _at(1, 18, 0) is tomorrow at 18:00.
  DateTime _at(int days, int hour, int minute) {
    return DateTime(_today.year, _today.month, _today.day + days, hour, minute);
  }

  static TimetableSlot _slot(
    String courseId,
    String room,
    int weekday,
    int startHour,
    int startMinute,
    int endHour,
    int endMinute,
  ) {
    return TimetableSlot(
      courseId: courseId,
      room: room,
      building: room.substring(0, 1),
      weekday: weekday,
      startMinute: startHour * 60 + startMinute,
      endMinute: endHour * 60 + endMinute,
    );
  }
}
