import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/screens/free_rooms_screen.dart';
import 'package:blueberry/screens/room_schedule_screen.dart';

import 'helpers.dart';

// Owner: Sardor.

/// The scrolling grid of room cards.
final _grid = find.descendant(
  of: find.byType(GridView),
  matching: find.byType(Scrollable),
);

void main() {
  testWidgets('shows a card for every free room', (tester) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    expect(find.text('Right now · 10:40 · 8 free'), findsOneWidget);
    expect(find.text('MATH309'), findsOneWidget);
    expect(find.text('Free for the rest of the day'), findsWidgets);

    // The rooms free for the shortest time are at the end of the grid.
    await tester.scrollUntilVisible(
      find.text('Free for 20 min'),
      300,
      scrollable: _grid,
    );
    expect(find.text('MATH208'), findsOneWidget);
  });

  testWidgets('the 2 h+ chip keeps only rooms free for 2 hours', (
    tester,
  ) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    await tester.tap(find.text('2 h+'));
    await tester.pumpAndSettle();

    expect(find.text('Right now · 10:40 · 7 free'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Free until 13:30').last,
      300,
      scrollable: _grid,
    );
    expect(find.text('Free for 20 min'), findsNothing);
  });

  testWidgets('tapping a room opens its schedule', (tester) async {
    await pumpScreen(tester, const FreeRoomsScreen());

    await tester.tap(find.text('MATH309'));
    await tester.pumpAndSettle();

    final screen = tester.widget<RoomScheduleScreen>(
      find.byType(RoomScheduleScreen),
    );
    expect(screen.room, 'MATH309');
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

    expect(find.text('MATH309'), findsOneWidget);
  });
}
