import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/room.dart';
import '../models/scheduled_class.dart';
import '../utils/formatters.dart';
import 'clock_provider.dart';
import 'schedule_provider.dart';
import 'timetable_provider.dart';

// Owner: Sardor. State for the Free rooms screen.

/// Rooms close at 22:00, so a room with no more classes today is free
/// until then.
const campusClosesMinute = 22 * 60;

/// A room that is free right now.
class FreeRoom {
  const FreeRoom({
    required this.room,
    required this.freeMinutes,
    this.nextClassMinute,
  });

  final Room room;

  /// Minutes from now until the next class, or until the campus closes.
  final int freeMinutes;

  /// When the next class in this room starts, or null if there is none
  /// today.
  final int? nextClassMinute;

  /// Free for an hour or more: shown green instead of amber.
  bool get isLong => freeMinutes >= 60;

  /// 'Free until 14:30', 'Free for 35 min' or 'Free for the rest of the day'.
  String get label {
    final next = nextClassMinute;
    if (next == null) return 'Free for the rest of the day';
    if (!isLong) return 'Free for ${formatDuration(freeMinutes)}';
    return 'Free until ${formatMinuteOfDay(next)}';
  }
}

/// Rooms free right now for at least the given number of minutes (0, 60
/// or 120), the longest free first: `ref.watch(freeRoomsProvider(60))`.
final freeRoomsProvider = FutureProvider.family<List<FreeRoom>, int>((
  ref,
  minMinutes,
) async {
  final now = ref.watch(clockProvider)();
  final roomsFuture = ref.watch(roomsProvider.future);
  final scheduleFuture = ref.watch(todayScheduleProvider.future);
  final rooms = await roomsFuture;
  final schedule = await scheduleFuture;

  return findFreeRooms(rooms, schedule, now, minMinutes: minMinutes);
});

/// The [rooms] with no class at [now], given today's [schedule] with its
/// room changes and cancellations applied.
List<FreeRoom> findFreeRooms(
  List<Room> rooms,
  List<ScheduledClass> schedule,
  DateTime now, {
  int minMinutes = 0,
}) {
  final minute = minuteOfDay(now);
  final free = <FreeRoom>[];

  for (final room in rooms) {
    final classes = schedule.where(
      (c) => c.room == room.name && !c.isCancelled && c.endMinute > minute,
    );
    // A class that has started and not ended means the room is in use.
    if (classes.any((c) => c.startMinute <= minute)) continue;

    final starts = classes.map((c) => c.startMinute).toList()..sort();
    final next = starts.isEmpty ? null : starts.first;
    final freeMinutes = (next ?? campusClosesMinute) - minute;
    if (freeMinutes <= 0 || freeMinutes < minMinutes) continue;

    free.add(
      FreeRoom(room: room, freeMinutes: freeMinutes, nextClassMinute: next),
    );
  }

  free.sort((a, b) => b.freeMinutes.compareTo(a.freeMinutes));
  return free;
}
