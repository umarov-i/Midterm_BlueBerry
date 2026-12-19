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

    expect(rooms.map((r) => r.room.name), [
      'A-101',
      'B-204',
      'C-305',
      'A-212',
      'C-118',
      'B-110',
    ]);
    expect(rooms.first.label, 'Free until 14:30');
    expect(rooms.last.label, 'Free for 20 min');
  });

  test('the 1 h+ and 2 h+ filters drop rooms free for less', () async {
    final container = makeContainer();

    final hourPlus = await container.read(freeRoomsProvider(60).future);
    final twoHoursPlus = await container.read(freeRoomsProvider(120).future);

    expect(hourPlus.length, 4);
    expect(twoHoursPlus.map((r) => r.room.name), ['A-101', 'B-204']);
  });

  test('a room with a class running now is not free', () {
    final data = SampleData(testNow);
    final schedule = scheduleForDay(testNow, data.timetable, data.updates);
    final noon = DateTime(2026, 12, 14, 12, 10);

    final rooms = findFreeRooms(SampleData.rooms, schedule, noon);

    // ECON101 is in B-110 and STAT202 in A-212 at 12:10.
    final names = rooms.map((r) => r.room.name);
    expect(names, isNot(contains('B-110')));
    expect(names, isNot(contains('A-212')));
  });

  test('after the last class a room is free for the rest of the day', () {
    final data = SampleData(testNow);
    final schedule = scheduleForDay(testNow, data.timetable, data.updates);
    final evening = DateTime(2026, 12, 14, 17, 0);

    final rooms = findFreeRooms(SampleData.rooms, schedule, evening);

    expect(rooms.length, SampleData.rooms.length);
    expect(rooms.first.label, 'Free for the rest of the day');
  });
}
