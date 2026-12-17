import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/ai_summary_provider.dart';
import 'package:blueberry/providers/auth_provider.dart';
import 'package:blueberry/services/ai_service.dart';
import 'package:blueberry/theme/app_theme.dart';
import 'package:blueberry/widgets/ai_summary_card.dart';

import 'helpers.dart';

// Owner: Elshod.

/// An AI service whose API answers with [text], or fails with [status].
AiService fakeAi({String text = '', int status = 200}) {
  return AiService(
    apiKey: 'test-key',
    client: MockClient(
      (_) async => http.Response(
        jsonEncode({
          'stop_reason': 'end_turn',
          'content': [
            {'type': 'text', 'text': text},
          ],
        }),
        status,
      ),
    ),
  );
}

Future<void> pumpCard(WidgetTester tester, AiService service) async {
  final container = ProviderContainer.test(
    overrides: [
      ...testOverrides(),
      aiServiceProvider.overrideWithValue(service),
    ],
    retry: (_, _) => null,
  );
  container
      .read(authProvider.notifier)
      .signIn(email: SampleData.student.email, role: SampleData.student.role);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: AiSummaryCard()),
      ),
    ),
  );
}

void main() {
  test("updatesToSummarize keeps today's changes and near deadlines", () {
    final updates = SampleData(testNow).updates;

    final picked = updatesToSummarize(updates, testNow);

    // u2 and u1 change today's classes; u3, u4 and u6 are due within 3 days.
    expect(picked.map((u) => u.id), ['u2', 'u1', 'u3', 'u4', 'u6']);
  });

  testWidgets('the button loads and shows the summary', (tester) async {
    await pumpCard(tester, fakeAi(text: 'CS301 is cancelled today.'));
    expect(find.text('Summarize today'), findsOneWidget);

    await tester.tap(find.text('Summarize today'));
    await tester.pumpAndSettle();

    expect(find.text('CS301 is cancelled today.'), findsOneWidget);
    expect(find.text('AI SUMMARY'), findsOneWidget);
  });

  testWidgets('an API error shows Retry, and Retry tries again', (
    tester,
  ) async {
    await pumpCard(tester, fakeAi(status: 529));

    await tester.tap(find.text('Summarize today'));
    await tester.pumpAndSettle();
    expect(find.text('The AI service is busy. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });
}