import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/free_rooms_provider.dart';
import 'package:blueberry/providers/schedule_provider.dart';

import 'helpers.dart';

// Owner: Sardor.

void main() {
  test('freeRoomsProvider lists free rooms, longest free first', () async {
    final container = makeContainer();

    final rooms = await container.read(freeRoomsProvider(0).future);

    // The other 19 study rooms have a class at 10:40 on Monday.
    expect(rooms.map((r) => r.room.name), [
      'MATH309',
      'MATH310',
      'MATH209',
      'MATH304',
      'MATH207',
      'MATH307',
      'MATH308',
      'MATH208',
    ]);
    expect(rooms.first.label, 'Free for the rest of the day');
    expect(rooms[4].label, 'Free until 14:30');
    expect(rooms.last.label, 'Free for 20 min');
  });

  test('the 1 h+ and 2 h+ filters drop rooms free for less', () async {
    final container = makeContainer();
    final data = SampleData(testNow);
    final schedule = scheduleForDay(testNow, data.timetable, data.updates);
    final noon = DateTime(2026, 12, 14, 12, 10);

    final hourPlus = await container.read(freeRoomsProvider(60).future);
    final twoHoursPlus = findFreeRooms(
      SampleData.rooms,
      schedule,
      noon,
      minMinutes: 120,
    );

    // MATH208 is free for 20 min at 10:40; MATH307 for 80 min at 12:10.
    expect(hourPlus.length, 7);
    expect(hourPlus.map((r) => r.room.name), isNot(contains('MATH208')));
    expect(twoHoursPlus.length, 5);
    expect(twoHoursPlus.map((r) => r.room.name), isNot(contains('MATH307')));
  });

  test('a room with a class running now is not free', () {
    final data = SampleData(testNow);
    final schedule = scheduleForDay(testNow, data.timetable, data.updates);
    final noon = DateTime(2026, 12, 14, 12, 10);

    final rooms = findFreeRooms(SampleData.rooms, schedule, noon);

    // CS331 is in UCA204 and PHYS613 in MATH208 at 12:10.
    final names = rooms.map((r) => r.room.name);
    expect(names, isNot(contains('UCA204')));
    expect(names, isNot(contains('MATH208')));
  });

  test('after the last class a room is free for the rest of the day', () {
    final data = SampleData(testNow);
    final schedule = scheduleForDay(testNow, data.timetable, data.updates);
    final evening = DateTime(2026, 12, 14, 17, 10);

    final rooms = findFreeRooms(SampleData.rooms, schedule, evening);

    // The other free rooms have an evening class at 18:00.
    final restOfDay = rooms.where((r) => r.nextClassMinute == null);
    expect(restOfDay.map((r) => r.room.name), [
      'MATH306',
      'MATH309',
      'MATH310',
    ]);
    expect(rooms.first.label, 'Free for the rest of the day');
    expect(rooms.last.label, 'Free for 50 min');
  });
}
