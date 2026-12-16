import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/room_schedule_provider.dart';
import 'package:blueberry/providers/schedule_provider.dart';

import 'helpers.dart';

// Owner: Sardor.

void main() {
  final data = SampleData(testNow);
  final schedule = scheduleForDay(testNow, data.timetable, data.updates);

  test('B-204 has its classes with the free gaps between them', () {
    final entries = buildRoomEntries('B-204', schedule);

    expect(entries.map((e) => e.isFree ? 'free' : e.lesson!.courseId), [
      'ENG105',
      'free',
      'PHYS110',
      'HIST110',
      'free',
    ]);
    final gap = entries[1];
    expect(gap.startMinute, 10 * 60 + 20);
    expect(gap.endMinute, 13 * 60);
  });

  test('a gap says which classes were cancelled or moved out', () {
    final entries = buildRoomEntries('A-101', schedule);

    final first = entries.first;
    expect(first.isFree, isTrue);
    expect(first.startMinute, 9 * 60);
    expect(first.endMinute, 14 * 60 + 30);
    expect(first.notes, ['CS301 cancelled', 'PHYS110 moved to B-204']);
  });

  test('roomScheduleProvider knows if the room is free now', () async {
    final container = makeContainer();

    final b204 = await container.read(roomScheduleProvider('B-204').future);
    final b110 = await container.read(roomScheduleProvider('B-110').future);

    expect(b204.room?.seats, 40);
    expect(b204.isFreeNow, isTrue);
    expect(b204.nextClassMinute, 13 * 60);
    expect(b110.nextClassMinute, 11 * 60);
  });

  test('a room is in use while a class runs', () {
    final day = RoomDay(
      room: null,
      entries: buildRoomEntries('B-204', schedule),
      nowMinute: 9 * 60 + 30,
    );

    expect(day.isFreeNow, isFalse);
    expect(day.current?.courseId, 'ENG105');
  });
}
