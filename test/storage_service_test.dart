import 'package:flutter_test/flutter_test.dart';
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
      expect(loaded?.email, 'a.karimov@newuu.uz');
      expect(loaded?.role, UserRole.professor);
      expect(loaded?.courseIds, ['CS301', 'CS210']);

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
  });
}
