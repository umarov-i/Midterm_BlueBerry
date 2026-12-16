import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/screens/room_schedule_screen.dart';

import 'helpers.dart';

// Owner: Sardor.

void main() {
  testWidgets('shows the room, its status and its classes', (tester) async {
    await pumpScreen(tester, const RoomScheduleScreen(room: 'B-204'));

    expect(find.text('B-204'), findsOneWidget);
    expect(find.text('Building B · 40 seats · Mon, Dec 14'), findsOneWidget);
    expect(find.text('Free until 13:00'), findsOneWidget);
    expect(find.text('FREE NOW'), findsOneWidget);
    expect(find.text('ENG105'), findsOneWidget);
    expect(find.text('13:00–14:20 · moved here today'), findsOneWidget);
  });

  testWidgets('a line marks the current time', (tester) async {
    await pumpScreen(tester, const RoomScheduleScreen(room: 'B-204'));

    expect(find.byKey(const Key('nowLine')), findsOneWidget);
  });

  testWidgets('a room without classes today shows the empty state', (
    tester,
  ) async {
    await pumpScreen(tester, const RoomScheduleScreen(room: 'Z-999'));

    expect(find.text('No classes in this room today'), findsOneWidget);
  });

  testWidgets('an error shows Retry, and Retry loads the day', (tester) async {
    final repository = FlakyRepository();
    await pumpScreen(
      tester,
      const RoomScheduleScreen(room: 'A-101'),
      repository: repository,
    );
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Free until 14:30'), findsOneWidget);
  });
}
