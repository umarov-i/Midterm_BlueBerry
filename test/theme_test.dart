import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/app.dart';
import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/screens/home_shell.dart';
import 'package:blueberry/theme/app_theme.dart';
import 'package:blueberry/widgets/update_type_tag.dart';

import 'helpers.dart';

// Owner: Elshod. The light and dark themes, and widgets following them.

/// How well [a] shows on [b], from 1 (not at all) to 21 (black on white).
/// 4.5 is the least that the accessibility guidelines (WCAG AA) allow for
/// normal text.
double contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// Every text color with the backgrounds the app shows it on.
Map<String, (Color, List<Color>)> textColors(AppColors c) {
  final pages = [c.background, c.surface, c.navBar];
  return {
    'text': (c.text, [...pages, c.surfaceRaised, c.primarySoft, c.freeSoft]),
    'textMuted': (
      c.textMuted,
      [
        ...pages,
        c.surfaceRaised,
        c.freeSoft,
        c.roomChangeSoft,
        c.cancelledSoft,
      ],
    ),
    'textFaint': (c.textFaint, pages),
    'primary': (c.primary, [...pages, c.surfaceRaised]),
    'cancelled': (c.cancelled, [...pages, c.cancelledSoft]),
    'roomChange': (c.roomChange, [...pages, c.roomChangeSoft]),
    'deadline': (c.deadline, [...pages, c.deadlineSoft]),
    'note': (c.note, [...pages, c.noteSoft]),
    'free': (c.free, [...pages, c.freeSoft]),
  };
}

/// Shows [screen] in [theme], signed in as the sample student.
Future<void> pumpThemed(
  WidgetTester tester,
  ThemeData theme,
  Widget screen,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: makeContainer(user: SampleData.student),
      child: MaterialApp(
        theme: theme,
        home: screen,
        onGenerateRoute: BlueBerryApp.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('each theme has its brightness and its own colors', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.light.background);

    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.dark.background);
  });

  test('lerp goes from one set of colors to the other', () {
    final start = AppColors.dark.lerp(AppColors.light, 0);
    final end = AppColors.dark.lerp(AppColors.light, 1);

    expect(start.background, AppColors.dark.background);
    expect(end.background, AppColors.light.background);
    expect(end.free, AppColors.light.free);
  });

  for (final (name, colors) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    test('every text color is readable in the $name theme', () {
      for (final MapEntry(key: color, value: (text, backgrounds)) in textColors(
        colors,
      ).entries) {
        for (final background in backgrounds) {
          expect(
            contrast(text, background),
            greaterThanOrEqualTo(4.5),
            reason: '$color on $background',
          );
        }
      }
    });
  }

  testWidgets('a widget takes its colors from the current theme', (
    tester,
  ) async {
    const tag = Scaffold(body: UpdateTypeTag(UpdateType.cancellation));
    Color? tagColor() =>
        tester.widget<Text>(find.text('CANCELLED')).style?.color;

    await pumpThemed(tester, AppTheme.dark, tag);
    expect(tagColor(), AppColors.dark.cancelled);

    await pumpThemed(tester, AppTheme.light, tag);
    expect(tagColor(), AppColors.light.cancelled);
  });

  testWidgets('every tab opens in the light theme', (tester) async {
    await pumpThemed(tester, AppTheme.light, const HomeShell());

    Color? titleColor(Finder title) => tester.widget<Text>(title).style?.color;
    expect(titleColor(find.textContaining('Today, ')), AppColors.light.text);

    // The page title and the tab have the same text, so tap the tab's icon.
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('soonest first'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.door_front_door_outlined));
    await tester.pumpAndSettle();
    expect(titleColor(find.text('Free rooms')), AppColors.light.text);
    expect(tester.takeException(), isNull);
  });
}
