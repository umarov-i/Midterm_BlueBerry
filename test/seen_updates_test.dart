import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/seen_updates_provider.dart';
import 'package:blueberry/screens/course_detail_screen.dart';
import 'package:blueberry/screens/home_shell.dart';
import 'package:blueberry/screens/login_screen.dart';

import 'helpers.dart';

// Owner: Asadxon.

void main() {
  test('read updates stay read after a restart', () async {
    final storage = MemoryStorage();
    final container = makeContainer(user: SampleData.student, storage: storage);

    await container.read(seenUpdatesProvider.notifier).markSeen('u2');
    final restarted = makeContainer(storage: storage);

    expect(restarted.read(seenUpdatesProvider), {'u2'});
  });

  testWidgets('Sign out goes back to Login and forgets the user', (
    tester,
  ) async {
    final storage = MemoryStorage()..user = SampleData.student;
    await pumpApp(tester, storage: storage);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeShell), findsNothing);
    expect(storage.user, isNull);
  });

  testWidgets('opening an update removes its New mark for good', (
    tester,
  ) async {
    final storage = MemoryStorage()..user = SampleData.student;
    await pumpApp(tester, storage: storage);
    await tester.pumpAndSettle();
    final card = find.ancestor(
      of: find.text('Moved to MATH109'),
      matching: find.byType(Card),
    );
    final newMark = find.descendant(of: card, matching: find.text('NEW'));
    expect(newMark, findsOneWidget);

    await tester.tap(find.text('Moved to MATH109'));
    await tester.pumpAndSettle();

    expect(newMark, findsNothing);
    expect(storage.seen[SampleData.student.id], {'u2'});
  });

  testWidgets('a screen reader tap opens the update, not the course', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final storage = MemoryStorage()..user = SampleData.student;
    await pumpApp(tester, storage: storage);
    await tester.pumpAndSettle();

    tester.semantics.tap(find.semantics.byLabel(RegExp('Moved to MATH109')));
    await tester.pumpAndSettle();

    expect(find.byType(CourseDetailScreen), findsNothing);
    expect(storage.seen[SampleData.student.id], {'u2'});
    semantics.dispose();
  });
}
