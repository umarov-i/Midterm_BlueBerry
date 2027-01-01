import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/theme/app_theme.dart';
import 'package:blueberry/widgets/async_value_view.dart';
import 'package:blueberry/widgets/update_type_tag.dart';

// Owner: Elshod.

Future<void> pumpView(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: child),
    ),
  );
}

Widget listView(AsyncValue<List<String>> value, {VoidCallback? onRetry}) {
  return AsyncValueView<List<String>>(
    value: value,
    onRetry: onRetry ?? () {},
    isEmpty: (items) => items.isEmpty,
    emptyMessage: 'No items',
    builder: (items) => Text(items.join(', ')),
  );
}

void main() {
  testWidgets('UpdateTypeTag shows each type in capitals', (tester) async {
    await pumpView(
      tester,
      const Column(
        children: [
          UpdateTypeTag(UpdateType.roomChange),
          UpdateTypeTag(UpdateType.cancellation),
          UpdateTypeTag(UpdateType.deadline),
          UpdateTypeTag(UpdateType.note),
        ],
      ),
    );

    expect(find.text('ROOM CHANGE'), findsOneWidget);
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('DEADLINE'), findsOneWidget);
    expect(find.text('NOTE'), findsOneWidget);
  });

  test('cancellations are red and room changes amber', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      final (cancelled, _) = updateTypeColors(colors, UpdateType.cancellation);
      final (roomChange, _) = updateTypeColors(colors, UpdateType.roomChange);
      expect(cancelled, colors.cancelled);
      expect(roomChange, colors.roomChange);
    }
  });

  testWidgets('AsyncValueView shows a spinner while loading', (tester) async {
    await pumpView(tester, listView(const AsyncLoading()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AsyncValueView shows an error with a working Retry', (
    tester,
  ) async {
    var retries = 0;
    await pumpView(
      tester,
      listView(
        AsyncError(Exception('offline'), StackTrace.empty),
        onRetry: () => retries++,
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(retries, 1);
  });

  testWidgets('AsyncValueView shows the empty message or the data', (
    tester,
  ) async {
    await pumpView(tester, listView(const AsyncData([])));
    expect(find.text('No items'), findsOneWidget);

    await pumpView(tester, listView(const AsyncData(['a', 'b'])));
    expect(find.text('a, b'), findsOneWidget);
  });
}
