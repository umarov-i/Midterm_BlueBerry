import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/app_user.dart';
import 'package:blueberry/services/storage_service.dart';

// Owner: Asadxon. shared_preferences runs on mock values, not on a phone.

void main() {
  group('PrefsStorageService', () {
    late PrefsStorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = PrefsStorageService(await SharedPreferences.getInstance());
    });

    test('saves, loads and clears the user', () async {
      expect(storage.loadUser(), isNull);

      await storage.saveUser(SampleData.professor);
      final loaded = storage.loadUser();
      expect(loaded?.email, 'm.khayotov@newuu.uz');
      expect(loaded?.role, UserRole.professor);
      expect(loaded?.courseIds, ['SE202']);

      await storage.clearUser();
      expect(storage.loadUser(), isNull);
    });

    test('a damaged saved user is ignored', () async {
      SharedPreferences.setMockInitialValues({'user': '{not json'});
      storage = PrefsStorageService(await SharedPreferences.getInstance());

      expect(storage.loadUser(), isNull);
    });

    test('keeps read updates per user', () async {
      await storage.saveSeenUpdates('a@newuu.uz', {'u1', 'u2'});

      expect(storage.loadSeenUpdates('a@newuu.uz'), {'u1', 'u2'});
      expect(storage.loadSeenUpdates('b@newuu.uz'), isEmpty);
    });

    test('saves the theme, which stays after a restart', () async {
      // Nothing picked yet: the same as the phone.
      expect(storage.loadThemeMode(), ThemeMode.system);

      await storage.saveThemeMode(ThemeMode.light);
      expect(storage.loadThemeMode(), ThemeMode.light);

      final restarted = PrefsStorageService(
        await SharedPreferences.getInstance(),
      );
      expect(restarted.loadThemeMode(), ThemeMode.light);
    });

    test('the theme stays after Sign out', () async {
      await storage.saveUser(SampleData.student);
      await storage.saveThemeMode(ThemeMode.dark);

      await storage.clearUser();

      expect(storage.loadThemeMode(), ThemeMode.dark);
    });

    test('an unknown saved theme means the same as the phone', () async {
      SharedPreferences.setMockInitialValues({'themeMode': 'sepia'});
      storage = PrefsStorageService(await SharedPreferences.getInstance());

      expect(storage.loadThemeMode(), ThemeMode.system);
    });
  });
}
