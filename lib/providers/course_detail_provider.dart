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
    final first = slots.first;
    final sameTime = slots.every(
      (slot) =>
          slot.startMinute == first.startMinute &&
          slot.endMinute == first.endMinute,
    );
    if (!sameTime) {
      // 'Mon 08:30–10:30, Thu 10:30–12:30'.
      return slots
          .map(
            (slot) =>
                '${shortWeekday(slot.weekday)} '
                '${formatTimeRange(slot.startMinute, slot.endMinute)}',
          )
          .join(', ');
    }
    final days = slots.map((slot) => shortWeekday(slot.weekday)).join(', ');
    return '$days · ${formatTimeRange(first.startMinute, first.endMinute)}';
  }

  /// 'Usually UCA214, Building UCA', or 'Usually Conference Hall' for a room
  /// outside the study buildings.
  String? get roomText {
    if (slots.isEmpty) return null;
    final first = slots.first;
    if (first.building.isEmpty) return 'Usually ${first.room}';
    return 'Usually ${first.room}, Building ${first.building}';
  }
}

/// One course's details: `ref.watch(courseDetailProvider('CS301'))`.
/// It watches updatesProvider, so a new post shows up here at once.
final courseDetailProvider = FutureProvider.family<CourseDetail, String>((
  ref,
  courseId,
) async {
  final now = ref.watch(clockProvider)();
  final coursesFuture = ref.watch(coursesByIdProvider.future);
  final slotsFuture = ref.watch(timetableProvider.future);
  final updatesFuture = ref.watch(updatesProvider.future);
  final courses = await coursesFuture;
  final slots = await slotsFuture;
  final updates = await updatesFuture;

  return CourseDetail(
    courseId: courseId,
    course: courses[courseId],
    slots: slots.where((slot) => slot.courseId == courseId).toList()
      ..sort((a, b) => a.weekday.compareTo(b.weekday)),
    updates: updates.where((update) => update.courseId == courseId).toList(),
    deadlines: upcomingDeadlines(updates, [courseId], now),
  );
});