import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/utils/formatters.dart';

// Owner: Mardon.

void main() {
  test('times and ranges use 24-hour clock with leading zeros', () {
    expect(formatMinuteOfDay(545), '09:05');
    expect(formatTimeRange(600, 680), '10:00–11:20');
    expect(formatClock(DateTime(2026, 12, 14, 7, 4)), '07:04');
  });

  test('durations', () {
    expect(formatDuration(35), '35 min');
    expect(formatDuration(120), '2 h');
    expect(formatDuration(140), '2 h 20 min');
  });

  test('dates', () {
    final thursday = DateTime(2026, 10, 22, 23, 59);
    expect(formatShortDate(thursday), 'Thu, Oct 22');
    expect(formatDue(thursday), 'Due Thu, Oct 22 at 23:59');
    expect(weekdayName(thursday.weekday), 'Thursday');
  });

  test('posted time: clock today, then Yesterday, weekday, date', () {
    final now = DateTime(2026, 10, 22, 10, 40);
    expect(formatPostedAt(DateTime(2026, 10, 22, 6, 17), now), '06:17');
    expect(formatPostedAt(DateTime(2026, 10, 21, 18, 0), now), 'Yesterday');
    expect(formatPostedAt(DateTime(2026, 10, 19, 9, 0), now), 'Mon');
    expect(formatPostedAt(DateTime(2026, 10, 8, 9, 0), now), 'Oct 8');
  });

  test('daysBetween counts calendar days, not 24-hour blocks', () {
    final lateThursday = DateTime(2026, 10, 22, 23, 0);
    final earlyFriday = DateTime(2026, 10, 23, 1, 0);
    expect(daysBetween(lateThursday, earlyFriday), 1);
    expect(isSameDay(lateThursday, DateTime(2026, 10, 22)), isTrue);
  });
}
