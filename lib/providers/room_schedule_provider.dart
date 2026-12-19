import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/room.dart';
import '../models/scheduled_class.dart';
import '../utils/formatters.dart';
import 'clock_provider.dart';
import 'schedule_provider.dart';
import 'timetable_provider.dart';

// Owner: Sardor. State for the Room schedule screen.

/// The schedule shows the room from 09:00 to 18:00.
const dayStartMinute = 9 * 60;
const dayEndMinute = 18 * 60;

/// Gaps shorter than this are too short to study in, so they are not shown.
const minGapMinutes = 15;

/// One row of the room's day: a class, or a free gap between classes.
class RoomEntry {
  RoomEntry.lesson(ScheduledClass this.lesson)
    : startMinute = lesson.startMinute,
      endMinute = lesson.endMinute,
      notes = const [];

  const RoomEntry.free(
    this.startMinute,
    this.endMinute, {
    this.notes = const [],
  }) : lesson = null;

  final int startMinute;
  final int endMinute;

  /// The class held in this room, or null for a free gap.
  final ScheduledClass? lesson;

  /// Why a gap is free today, e.g. 'CS301 cancelled'.
  final List<String> notes;

  bool get isFree => lesson == null;

  bool contains(int minute) => minute >= startMinute && minute < endMinute;
}

/// One room's day.
class RoomDay {
  const RoomDay({
    required this.room,
    required this.entries,
    required this.nowMinute,
  });

  /// The room's building and seats, or null if the room is unknown.
  final Room? room;

  /// Classes and free gaps, earliest first.
  final List<RoomEntry> entries;
  final int nowMinute;

  /// The class running now, if there is one.
  ScheduledClass? get current {
    for (final entry in entries) {
      if (!entry.isFree && entry.contains(nowMinute)) return entry.lesson;
    }
    return null;
  }

  bool get isFreeNow => current == null;

  /// When the next class starts, or null if there are no more today.
  int? get nextClassMinute {
    for (final entry in entries) {
      if (!entry.isFree && entry.startMinute > nowMinute) {
        return entry.startMinute;
      }
    }
    return null;
  }
}

/// One room's day: `ref.watch(roomScheduleProvider('B-204'))`.
final roomScheduleProvider = FutureProvider.family<RoomDay, String>((
  ref,
  name,
) async {
  final now = ref.watch(clockProvider)();
  final roomsFuture = ref.watch(roomsProvider.future);
  final scheduleFuture = ref.watch(todayScheduleProvider.future);
  final rooms = await roomsFuture;
  final schedule = await scheduleFuture;

  return RoomDay(
    room: rooms.where((room) => room.name == name).firstOrNull,
    entries: buildRoomEntries(name, schedule),
    nowMinute: minuteOfDay(now),
  );
});

/// The classes in room [name] today, with the free gaps between them.
/// Gaps note the classes that were cancelled or moved out of the room.
List<RoomEntry> buildRoomEntries(String name, List<ScheduledClass> schedule) {
  final lessons =
      schedule.where((c) => c.room == name && !c.isCancelled).toList()
        ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
  // Classes that would be here, but were cancelled or moved elsewhere today.
  final freed = schedule.where(
    (c) => c.slot.room == name && (c.isCancelled || c.room != name),
  );

  final entries = <RoomEntry>[];
  void addGap(int start, int end) {
    if (end - start < minGapMinutes) return;
    final notes = [
      for (final c in freed)
        if (c.startMinute < end && c.endMinute > start)
          c.isCancelled
              ? '${c.courseId} cancelled'
              : '${c.courseId} moved to ${c.room}',
    ];
    entries.add(RoomEntry.free(start, end, notes: notes));
  }

  var cursor = dayStartMinute;
  for (final lesson in lessons) {
    addGap(cursor, lesson.startMinute);
    entries.add(RoomEntry.lesson(lesson));
    if (lesson.endMinute > cursor) cursor = lesson.endMinute;
  }
  addGap(cursor, dayEndMinute);
  return entries;
}
