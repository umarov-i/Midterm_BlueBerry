import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/auth_provider.dart';
import 'package:blueberry/screens/home_shell.dart';
import 'package:blueberry/screens/login_screen.dart';

import 'helpers.dart';

// Owner: Asadxon. Restarts are simulated by a new container or app that
// reads the same storage.

void main() {
  test('the signed-in user is still there after a restart', () async {
    final storage = MemoryStorage();
    makeContainer(user: SampleData.student, storage: storage);

    final restarted = makeContainer(storage: storage);

    expect(restarted.read(authProvider)?.name, 'Elshod Xushvaqtov');
  });

  test('signing out forgets the saved user', () async {
    final storage = MemoryStorage();
    final container = makeContainer(user: SampleData.student, storage: storage);

    await container.read(authProvider.notifier).signOut();

    expect(container.read(authProvider), isNull);
    expect(storage.user, isNull);
  });

  testWidgets('a saved user skips Login', (tester) async {
    final storage = MemoryStorage()..user = SampleData.student;

    await pumpApp(tester, storage: storage);
    await tester.pumpAndSettle();

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('signing in saves the user', (tester) async {
    final storage = MemoryStorage();

    await pumpApp(tester, storage: storage);
    await signInThroughForm(tester, asProfessor: false);

    expect(storage.user?.email, 'e.xushvaqtov@newuu.uz');
  });
}
