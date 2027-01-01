import 'dart:convert';

import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

// Owner: Asadxon. Keeps data on the phone so it survives an app restart.

/// What the app saves on the phone: the signed-in user, which updates each
/// user has opened, and the theme picked on this phone.
abstract interface class StorageService {
  /// The saved user, or null if nobody is signed in.
  AppUser? loadUser();
  Future<void> saveUser(AppUser user);
  Future<void> clearUser();

  /// Ids of the updates [userId] has opened.
  Set<String> loadSeenUpdates(String userId);
  Future<void> saveSeenUpdates(String userId, Set<String> updateIds);

  /// The theme picked on this phone: light, dark, or [ThemeMode.system]
  /// (the same as the phone) if nobody picked one yet. It stays after
  /// Sign out, since it belongs to the phone, not to the user.
  ThemeMode loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
}

/// Saves with shared_preferences: key-value pairs stored by Android and iOS.
class PrefsStorageService implements StorageService {
  PrefsStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _userKey = 'user';
  static String _seenKey(String userId) => 'seen.$userId';
  static const _themeKey = 'themeMode';

  @override
  AppUser? loadUser() {
    final saved = _prefs.getString(_userKey);
    if (saved == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Saved by an older version of the app, or damaged: sign in again.
      return null;
    }
  }

  @override
  Future<void> saveUser(AppUser user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  @override
  Future<void> clearUser() async {
    await _prefs.remove(_userKey);
  }

  @override
  Set<String> loadSeenUpdates(String userId) {
    return (_prefs.getStringList(_seenKey(userId)) ?? const []).toSet();
  }

  @override
  Future<void> saveSeenUpdates(String userId, Set<String> updateIds) async {
    await _prefs.setStringList(_seenKey(userId), updateIds.toList());
  }

  @override
  ThemeMode loadThemeMode() {
    // Saved by name: 'light', 'dark' or 'system'. Anything else, such as
    // nothing saved yet, means the same as the phone.
    final saved = _prefs.getString(_themeKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }
}
