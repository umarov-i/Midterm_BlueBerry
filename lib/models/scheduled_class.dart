import 'course_update.dart';
import 'timetable_slot.dart';

// Owner: Mardon.

/// A timetable slot on one day, after that day's room changes and
/// cancellations are applied. Today's classes, Free rooms and Room schedule
/// all use it, so a class moved to B-204 shows up there and not in A-101.
class ScheduledClass {
  const ScheduledClass({required this.slot, required this.room, this.change});

  final TimetableSlot slot;

  /// Where the class happens today: the new room after a room change.
  final String room;

  /// Today's room change or cancellation for this class, if there is one.
  final CourseUpdate? change;

  String get courseId => slot.courseId;
  int get startMinute => slot.startMinute;
  int get endMinute => slot.endMinute;

  /// 'B-204' -> 'B'.
  String get building => room.split('-').first;

  bool get isCancelled => change?.type == UpdateType.cancellation;
  bool get isMoved => change?.type == UpdateType.roomChange;
}
