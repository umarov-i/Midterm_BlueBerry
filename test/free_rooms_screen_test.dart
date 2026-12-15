import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/screens/free_rooms_screen.dart';
import 'package:blueberry/screens/room_schedule_screen.dart';

import 'helpers.dart';

// Owner: Sardor.

void main() {
  testWidgets('shows a card for every free room', (tester) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    expect(find.text('Right now · 10:40 · 6 free'), findsOneWidget);
    expect(find.text('A-101'), findsOneWidget);
    expect(find.text('Free until 14:30'), findsOneWidget);
    expect(find.text('Free for 35 min'), findsOneWidget);
  });

  testWidgets('the 2 h+ chip keeps only rooms free for 2 hours', (
    tester,
  ) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    await tester.tap(find.text('2 h+'));
    await tester.pumpAndSettle();

    expect(find.text('Right now · 10:40 · 2 free'), findsOneWidget);
    expect(find.text('C-118'), findsNothing);
    expect(find.text('B-204'), findsOneWidget);
  });

  testWidgets('tapping a room opens its schedule', (tester) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    await tester.tap(find.text('B-204'));
    await tester.pumpAndSettle();

    final screen = tester.widget<RoomScheduleScreen>(
      find.byType(RoomScheduleScreen),
    );
    expect(screen.room, 'B-204');
  });

  testWidgets('an error shows Retry, and Retry loads the rooms', (
    tester,
  ) async {
    final repository = FlakyRepository();
    await pumpScreen(tester, const FreeRoomsScreen(), repository: repository);
    expect(find.text('Retry'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('A-101'), findsOneWidget);
  });
}
