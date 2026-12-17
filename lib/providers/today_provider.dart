import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course_update.dart';
import '../models/scheduled_class.dart';
import '../utils/formatters.dart';
import 'auth_provider.dart';
import 'clock_provider.dart';
import 'schedule_provider.dart';
import 'updates_provider.dart';

// Owner: Istamjon. State for the Today feed.

/// Updates older than this many days are left out of the feed. Course
/// detail still shows them.
const feedDays = 7;

/// Everything the Today feed shows.
class TodayFeed {
  const TodayFeed({required this.classes, required this.updates});

  /// The user's classes today, earliest first, with today's room changes and
  /// cancellations applied.
  final List<ScheduledClass> classes;

  /// Updates to the user's courses from the last [feedDays] days, newest first.
  final List<CourseUpdate> updates;

  /// How many of today's classes were moved or cancelled, for the banner
  /// "2 changes to your classes today".
  int get changeCount => classes.where((c) => c.change != null).length;
}

final todayFeedProvider = FutureProvider<TodayFeed>((ref) async {
  final user = ref.watch(authProvider);
  final now = ref.watch(clockProvider)();
  // Start both loads before waiting, so they run at the same time.
  final scheduleFuture = ref.watch(todayScheduleProvider.future);
  final updatesFuture = ref.watch(updatesProvider.future);
  final schedule = await scheduleFuture;
  final updates = await updatesFuture;

  final courseIds = user?.courseIds ?? const <String>[];
  return TodayFeed(
    classes: [
      for (final scheduled in schedule)
        if (courseIds.contains(scheduled.courseId)) scheduled,
    ],
    updates: recentUpdates(updates, courseIds, now),
  );
});

/// The updates of [courseIds] posted in the last [feedDays] days, in the
/// same order as [updates].
List<CourseUpdate> recentUpdates(
  List<CourseUpdate> updates,
  List<String> courseIds,
  DateTime now,
) {
  return [
    for (final update in updates)
      if (courseIds.contains(update.courseId) &&
          daysBetween(update.postedAt, now) < feedDays)
        update,
  ];
}
