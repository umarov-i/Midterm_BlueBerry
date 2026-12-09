// Owner: Mardon.
// Turns dates, times and durations into the text the Figma frames show.

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// 4 (Thursday) -> 'Thursday'.
String weekdayName(int weekday) => _weekdays[weekday - 1];

/// 4 (Thursday) -> 'Thu'.
String shortWeekday(int weekday) => weekdayName(weekday).substring(0, 3);

/// -> 'Oct'.
String monthShort(DateTime date) => _months[date.month - 1];

/// -> 'Oct 22'.
String formatMonthDay(DateTime date) => '${monthShort(date)} ${date.day}';

/// -> 'Thu, Oct 22'.
String formatShortDate(DateTime date) {
  return '${shortWeekday(date.weekday)}, ${formatMonthDay(date)}';
}

/// Minutes after midnight -> '09:05'.
String formatMinuteOfDay(int minute) {
  final hours = (minute ~/ 60).toString().padLeft(2, '0');
  final minutes = (minute % 60).toString().padLeft(2, '0');
  return '$hours:$minutes';
}

/// -> '10:40'.
String formatClock(DateTime time) => formatMinuteOfDay(minuteOfDay(time));

/// (600, 680) -> '10:00–11:20'.
String formatTimeRange(int startMinute, int endMinute) {
  return '${formatMinuteOfDay(startMinute)}–${formatMinuteOfDay(endMinute)}';
}

/// 35 -> '35 min', 120 -> '2 h', 140 -> '2 h 20 min'.
String formatDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

/// -> 'Due Fri, Oct 23 at 23:59'.
String formatDue(DateTime due) {
  return 'Due ${formatShortDate(due)} at ${formatClock(due)}';
}

/// When an update was posted: '06:17' today, then 'Yesterday', a weekday
/// name during the last week, and 'Oct 8' before that.
String formatPostedAt(DateTime posted, DateTime now) {
  final days = daysBetween(posted, now);
  if (days <= 0) return formatClock(posted);
  if (days == 1) return 'Yesterday';
  if (days < 7) return shortWeekday(posted.weekday);
  return formatMonthDay(posted);
}

/// 10:40 -> 640.
int minuteOfDay(DateTime time) => time.hour * 60 + time.minute;

/// Calendar days from [from] to [to], ignoring the time of day:
/// Thursday 23:00 to Friday 01:00 is 1 day.
int daysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

bool isSameDay(DateTime a, DateTime b) => daysBetween(a, b) == 0;
