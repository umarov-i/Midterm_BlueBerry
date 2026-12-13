import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course_update.dart';
import '../utils/formatters.dart';
import 'auth_provider.dart';
import 'clock_provider.dart';
import 'updates_provider.dart';

// Owner: Asadxon. State for the Deadlines screen.

/// Upcoming deadlines of the user's courses, soonest first. The argument
/// is a course id to show only that course, or null for all of them:
/// `ref.watch(deadlinesProvider('CS301'))`.
final deadlinesProvider = FutureProvider.family<List<CourseUpdate>, String?>((
  ref,
  courseId,
) async {
  final user = ref.watch(authProvider);
  final now = ref.watch(clockProvider)();
  final updates = await ref.watch(updatesProvider.future);

  final courseIds = courseId == null
      ? user?.courseIds ?? const <String>[]
      : [courseId];
  return upcomingDeadlines(updates, courseIds, now);
});

/// The deadlines of [courseIds] that are not due yet, soonest first.
List<CourseUpdate> upcomingDeadlines(
  List<CourseUpdate> updates,
  List<String> courseIds,
  DateTime now,
) {
  final deadlines = [
    for (final update in updates)
      if (update.type == UpdateType.deadline &&
          update.dueAt != null &&
          update.dueAt!.isAfter(now) &&
          courseIds.contains(update.courseId))
        update,
  ];
  deadlines.sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
  return deadlines;
}

/// A section of the Deadlines list: "This week", "Next week" or "Later".
class DeadlineGroup {
  const DeadlineGroup(this.label, this.deadlines);

  final String label;
  final List<CourseUpdate> deadlines;
}

/// Splits [deadlines] (soonest first) by calendar week, Monday to Sunday.
/// Empty sections are left out.
List<DeadlineGroup> groupByWeek(List<CourseUpdate> deadlines, DateTime now) {
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  final nextMonday = DateTime(monday.year, monday.month, monday.day + 7);
  final mondayAfter = DateTime(monday.year, monday.month, monday.day + 14);

  final thisWeek = <CourseUpdate>[];
  final nextWeek = <CourseUpdate>[];
  final later = <CourseUpdate>[];
  for (final deadline in deadlines) {
    final due = deadline.dueAt!;
    if (due.isBefore(nextMonday)) {
      thisWeek.add(deadline);
    } else if (due.isBefore(mondayAfter)) {
      nextWeek.add(deadline);
    } else {
      later.add(deadline);
    }
  }

  return [
    if (thisWeek.isNotEmpty) DeadlineGroup('This week', thisWeek),
    if (nextWeek.isNotEmpty) DeadlineGroup('Next week', nextWeek),
    if (later.isNotEmpty) DeadlineGroup('Later', later),
  ];
}

/// How close a deadline is, which sets the color of its "days left" pill.
enum Urgency { urgent, soon, later }

/// Less than 36 hours left is urgent (red), up to 2 days is soon (amber).
Urgency urgencyOf(DateTime due, DateTime now) {
  if (due.difference(now).inHours < 36) return Urgency.urgent;
  if (daysBetween(now, due) <= 2) return Urgency.soon;
  return Urgency.later;
}

/// 'Due today', '1 day left' or '7 days'.
String daysLeftLabel(DateTime due, DateTime now) {
  final days = daysBetween(now, due);
  if (days <= 0) return 'Due today';
  if (days == 1) return '1 day left';
  return '$days days';
}
