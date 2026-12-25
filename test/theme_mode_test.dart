import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/theme_mode_provider.dart';
import 'package:blueberry/screens/login_screen.dart';
import 'package:blueberry/screens/today_feed_screen.dart';
import 'package:blueberry/theme/app_theme.dart';

import 'helpers.dart';

// Owner: Mardon. The theme button, and the theme the whole app uses.

/// The brightness of the theme [screen] is drawn with.
Brightness brightnessOf(WidgetTester tester, Type screen) {
  return Theme.of(tester.element(find.byType(screen))).brightness;
}

/// Opens the theme menu and picks [label].
Future<void> pickTheme(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Theme'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  test('picking a theme changes the state and saves it', () async {
    final storage = MemoryStorage();
    final container = makeContainer(storage: storage);
    expect(container.read(themeModeProvider), ThemeMode.system);

    await container.read(themeModeProvider.notifier).pick(ThemeMode.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(storage.themeMode, ThemeMode.dark);
  });

  testWidgets('until a theme is picked, the app follows the phone', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await pumpApp(tester);
    expect(brightnessOf(tester, LoginScreen), Brightness.dark);

    // The phone switches to light, and so does the app.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightnessOf(tester, LoginScreen), Brightness.light);
  });

  testWidgets('picking Dark on Login switches the app and saves the pick', (
    tester,
  ) async {
    final storage = MemoryStorage();
    await pumpApp(tester, storage: storage);
    expect(brightnessOf(tester, LoginScreen), Brightness.light);

    await pickTheme(tester, 'Dark');

    expect(brightnessOf(tester, LoginScreen), Brightness.dark);
    expect(storage.themeMode, ThemeMode.dark);
    // The status bar icons turn light, to show on the dark background.
    final statusBar = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(statusBar.value, SystemUiOverlayStyle.light);
  });

  testWidgets('the picked theme stays after a restart', (tester) async {
    final storage = MemoryStorage()..themeMode = ThemeMode.dark;

    await pumpApp(tester, storage: storage);

    // Dark, although the test phone is light.
    expect(brightnessOf(tester, LoginScreen), Brightness.dark);
  });

  testWidgets('the Today feed has the theme button too', (tester) async {
    final storage = MemoryStorage()
      ..user = SampleData.student
      ..themeMode = ThemeMode.dark;
    await pumpApp(tester, storage: storage);
    await tester.pumpAndSettle();
    expect(brightnessOf(tester, TodayFeedScreen), Brightness.dark);

    await pickTheme(tester, 'Light');

    expect(brightnessOf(tester, TodayFeedScreen), Brightness.light);
    final title = tester.widget<Text>(find.textContaining('Today, '));
    expect(title.style?.color, AppColors.light.text);
    expect(storage.themeMode, ThemeMode.light);
  });
}
