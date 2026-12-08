// Owner: Asadxon.

/// One weekly class from the EduPage timetable, e.g. CS301 on Tuesdays
/// 10:00–11:20 in A-101. One list of slots drives Today's classes, Free rooms
/// and Room schedule.
class TimetableSlot {
  const TimetableSlot({
    required this.courseId,
    required this.room,
    required this.building,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      courseId: json['courseId'] as String,
      room: json['room'] as String,
      building: json['building'] as String,
      weekday: json['weekday'] as int,
      startMinute: json['startMinute'] as int,
      endMinute: json['endMinute'] as int,
    );
  }

  final String courseId;
  final String room;
  final String building;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7).
  final int weekday;

  /// Minutes after midnight: 10:00 is 600.
  final int startMinute;
  final int endMinute;

  bool isOnDay(DateTime day) => day.weekday == weekday;

  /// Whether a class is running in this slot at [time].
  /// The slot is busy from its start up to, but not including, its end.
  bool isBusyAt(DateTime time) {
    if (!isOnDay(time)) return false;
    final minute = time.hour * 60 + time.minute;
    return minute >= startMinute && minute < endMinute;
  }

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'room': room,
      'building': building,
      'weekday': weekday,
      'startMinute': startMinute,
      'endMinute': endMinute,
    };
  }
}
