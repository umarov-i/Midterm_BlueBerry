import 'course_update.dart';
import 'timetable_slot.dart';

// Owner: Mardon.

/// The building of a room: the letters before its number.
/// 'UCA205' -> 'UCA', 'MATH104' -> 'MATH', and '' for a room without a
/// number, such as 'Conference Hall'.
String buildingOf(String room) {
  return RegExp(r'^[A-Za-z]+(?=-?\d)').stringMatch(room) ?? '';
}

/// A timetable slot on one day, after that day's room changes and
/// cancellations are applied. Today's classes, Free rooms and Room schedule
/// all use it, so a class moved to MATH204 shows up there and not in UCA204.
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

  /// 'UCA204' -> 'UCA'.
  String get building => buildingOf(room);

  bool get isCancelled => change?.type == UpdateType.cancellation;
  bool get isMoved => change?.type == UpdateType.roomChange;
}
