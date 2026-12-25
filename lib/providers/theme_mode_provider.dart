import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'storage_provider.dart';

// Owner: Mardon.

/// The theme picked with the theme button: light, dark, or
/// [ThemeMode.system] to follow the phone. `BlueBerryApp` watches it. The
/// pick is saved on the phone, so the app opens in it after a restart.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(storageProvider).loadThemeMode();

  /// Switches the whole app to [mode] at once and saves it.
  Future<void> pick(ThemeMode mode) async {
    state = mode;
    await ref.read(storageProvider).saveThemeMode(mode);
  }
}
