import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/app.dart';
import 'package:blueberry/data/campus_repository.dart';
import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/app_user.dart';
import 'package:blueberry/models/course.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/models/room.dart';
import 'package:blueberry/models/timetable_slot.dart';
import 'package:blueberry/providers/auth_provider.dart';
import 'package:blueberry/providers/clock_provider.dart';
import 'package:blueberry/providers/repository_provider.dart';
import 'package:blueberry/providers/storage_provider.dart';
import 'package:blueberry/services/storage_service.dart';
import 'package:blueberry/theme/app_theme.dart';

// Shared setup for tests. Not a test file itself (no _test.dart suffix).

/// Monday 14 December 2026, 10:40. Every test runs at this time, so the
/// sample data always gives the same classes, rooms and deadlines.
final testNow = DateTime(2026, 12, 14, 10, 40);

/// Makes the app use sample data at [testNow], and save to [storage]
/// (in memory unless a test passes its own).
List<Override> testOverrides({
  CampusRepository? repository,
  StorageService? storage,
}) {
  return [
    clockProvider.overrideWithValue(() => testNow),
    campusRepositoryProvider.overrideWithValue(
      repository ?? SampleCampusRepository(testNow),
    ),
    storageProvider.overrideWithValue(storage ?? MemoryStorage()),
  ];
}

/// A provider container for unit tests, optionally with [user] signed in.
ProviderContainer makeContainer({
  AppUser? user,
  CampusRepository? repository,
  StorageService? storage,
}) {
  final container = ProviderContainer.test(
    overrides: testOverrides(repository: repository, storage: storage),
    retry: (_, _) => null,
  );
  if (user != null) {
    container
        .read(authProvider.notifier)
        .signIn(email: user.email, role: user.role);
  }
  return container;
}

/// Starts the whole app: on Login, or on Home if [storage] has a saved user.
Future<void> pumpApp(WidgetTester tester, {StorageService? storage}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(storage: storage),
      retry: (_, _) => null,
      child: const BlueBerryApp(),
    ),
  );
}

/// Fills in the Login form and signs in.
Future<void> signInThroughForm(
  WidgetTester tester, {
  required bool asProfessor,
  String email = 'e.xushvaqtov@newuu.uz',
}) async {
  if (asProfessor) {
    await tester.tap(find.text('Professor'));
    await tester.pump();
  }
  await tester.enterText(find.byKey(const Key('emailField')), email);
  await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
  await tester.ensureVisible(find.text('Sign in'));
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

/// Shows one [screen] with [user] signed in, using the app's theme and
/// routes. Returns the container so the test can read providers.
Future<ProviderContainer> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  AppUser user = SampleData.student,
  CampusRepository? repository,
}) async {
  final container = makeContainer(user: user, repository: repository);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark,
        home: screen,
        onGenerateRoute: BlueBerryApp.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// The provider container the app under test uses.
ProviderContainer containerOf(WidgetTester tester) {
  return ProviderScope.containerOf(tester.element(find.byType(Navigator)));
}

/// A data source whose every call fails, for testing error states.
/// Set [failing] to false to make the next calls succeed, like after Retry.
class FlakyRepository implements CampusRepository {
  FlakyRepository() : _data = SampleCampusRepository(testNow);

  final SampleCampusRepository _data;
  bool failing = true;

  Future<T> _call<T>(Future<T> Function() action) async {
    if (failing) throw Exception('No connection');
    return action();
  }

  @override
  Future<List<Course>> fetchCourses() => _call(_data.fetchCourses);

  @override
  Future<List<Room>> fetchRooms() => _call(_data.fetchRooms);

  @override
  Future<List<TimetableSlot>> fetchTimetable() => _call(_data.fetchTimetable);

  @override
  Future<List<CourseUpdate>> fetchUpdates() => _call(_data.fetchUpdates);

  @override
  Future<CourseUpdate> postUpdate(CourseUpdate update) {
    return _call(() => _data.postUpdate(update));
  }
}

/// Keeps saved data in memory, so tests don't need shared_preferences.
class MemoryStorage implements StorageService {
  AppUser? user;
  final Map<String, Set<String>> seen = {};
  ThemeMode themeMode = ThemeMode.system;

  @override
  AppUser? loadUser() => user;

  @override
  Future<void> saveUser(AppUser user) async => this.user = user;

  @override
  Future<void> clearUser() async => user = null;

  @override
  Set<String> loadSeenUpdates(String userId) => {...?seen[userId]};

  @override
  Future<void> saveSeenUpdates(String userId, Set<String> updateIds) async {
    seen[userId] = {...updateIds};
  }

  @override
  ThemeMode loadThemeMode() => themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async => themeMode = mode;
}
