import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/course_update.dart';
import '../models/timetable_slot.dart';
import '../utils/formatters.dart';
import 'clock_provider.dart';
import 'courses_provider.dart';
import 'deadlines_provider.dart';
import 'timetable_provider.dart';
import 'updates_provider.dart';

// Owner: Istamjon. State for the Course detail screen.

/// Everything Course detail shows about one course.
class CourseDetail {
  const CourseDetail({
    required this.courseId,
    required this.course,
    required this.slots,
    required this.updates,
    required this.deadlines,
  });

  final String courseId;

  /// The course's title and professor, or null if the id is unknown.
  final Course? course;

  /// The course's weekly classes, Monday first.
  final List<TimetableSlot> slots;

  /// Every update of the course, newest first.
  final List<CourseUpdate> updates;

  /// The course's upcoming deadlines, soonest first.
  final List<CourseUpdate> deadlines;

  /// 'Mon, Wed · 10:00–11:20', or null if the course has no classes.
  String? get scheduleText {
    if (slots.isEmpty) return null;
    final days = slots.map((slot) => shortWeekday(slot.weekday)).join(', ');
    final first = slots.first;
    return '$days · ${formatTimeRange(first.startMinute, first.endMinute)}';
  }

  /// 'Usually A-101, Building A'.
  String? get roomText {
    if (slots.isEmpty) return null;
    final first = slots.first;
    return 'Usually ${first.room}, Building ${first.building}';
  }
}
