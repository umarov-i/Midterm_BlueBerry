import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course_update.dart';
import '../models/scheduled_class.dart';
import '../models/timetable_slot.dart';
import 'clock_provider.dart';
import 'timetable_provider.dart';
import 'updates_provider.dart';

// Owner: Mardon.

/// Every class on campus today, with today's room changes and cancellations
/// applied, earliest first.
final todayScheduleProvider = FutureProvider<List<ScheduledClass>>((ref) async {
  final now = ref.watch(clockProvider)();
  final slotsFuture = ref.watch(timetableProvider.future);
  final updatesFuture = ref.watch(updatesProvider.future);

  return scheduleForDay(now, await slotsFuture, await updatesFuture);
});

/// The classes on [day]. A class whose course has a room change for that day
/// moves to the new room; one with a cancellation is kept but marked, so
/// Today's classes can show it crossed out.
List<ScheduledClass> scheduleForDay(
  DateTime day,
  List<TimetableSlot> slots,
  List<CourseUpdate> updates,
) {
  final changes = <String, CourseUpdate>{};
  for (final update in updates) {
    final isClassChange =
        update.type == UpdateType.roomChange ||
        update.type == UpdateType.cancellation;
    if (isClassChange && update.affectsDay(day)) {
      changes.putIfAbsent(update.courseId, () => update);
    }
  }

  final classes = [
    for (final slot in slots)
      if (slot.isOnDay(day))
        ScheduledClass(
          slot: slot,
          room: changes[slot.courseId]?.newRoom ?? slot.room,
          change: changes[slot.courseId],
        ),
  ];
  classes.sort((a, b) => a.startMinute.compareTo(b.startMinute));
  return classes;
}
