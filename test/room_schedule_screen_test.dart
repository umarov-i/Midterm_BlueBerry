import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/screens/room_schedule_screen.dart';

import 'helpers.dart';

// Owner: Sardor.

void main() {
  testWidgets('shows the room, its status and its classes', (tester) async {
    await pumpScreen(tester, const RoomScheduleScreen(room: 'MATH109'));

    expect(find.text('MATH109'), findsOneWidget);
    expect(find.text('Building MATH · 30 seats · Mon, Dec 14'), findsOneWidget);
    expect(find.text('In use until 11:30'), findsOneWidget);
    expect(find.text('IN USE'), findsOneWidget);
    expect(find.text('CS360'), findsOneWidget);
    expect(find.text('08:30–10:30 · moved here today'), findsOneWidget);
  });

  testWidgets('a line marks the current time', (tester) async {
    await pumpScreen(tester, const RoomScheduleScreen(room: 'MATH109'));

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
      const RoomScheduleScreen(room: 'MATH207'),
      repository: repository,
    );
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Free until 14:30'), findsOneWidget);
  });
}
