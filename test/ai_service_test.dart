import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course.dart';
import 'package:blueberry/services/ai_service.dart';
import 'package:blueberry/utils/formatters.dart';

import 'helpers.dart';

// Owner: Elshod. The AI API is answered by MockClient, so no key is needed.

/// A Messages API answer with a thinking block before the text, as the
/// real API can send.
Map<String, dynamic> messageWith(String text, {String stop = 'end_turn'}) {
  return {
    'type': 'message',
    'role': 'assistant',
    'model': 'claude-opus-5-5',
    'stop_reason': stop,
    'content': [
      {'type': 'thinking', 'thinking': '', 'signature': 'abc'},
      {'type': 'text', 'text': text},
    ],
  };
}

void main() {
  final updates = SampleData(testNow).updates.take(3).toList();
  final courses = {for (final c in SampleData.courses) c.id: c};

  group('buildSummaryPrompt', () {
    test('has the date and one line per update', () {
      final prompt = buildSummaryPrompt(updates, courses, testNow);

      // The new room and the day come from the real timetable.
      final moved = updates.first;
      final room = moved.newRoom;
      final day = formatShortDate(moved.affectedDate!);

      expect(room, matches(r'^[A-Z]+\d{3}$'));
      expect(prompt, startsWith('Today is Monday, Dec 14, 10:40.'));
      expect(
        prompt,
        contains(
          '- CS360 (Fundamentals of Software Engineering) room change: '
          'Moved to $room on $day.',
        ),
      );
      expect(prompt, contains('SE202 (Mobile Programming) cancelled'));
      expect(prompt, contains('Problem set 4, Due Tue, Dec 15 at 23:59.'));
      expect('\n'.allMatches(prompt).length, 3);
    });

    test('a course missing from the list is named by its id', () {
      final prompt = buildSummaryPrompt(
        updates,
        const <String, Course>{},
        testNow,
      );

      expect(prompt, contains('- CS360 room change'));
    });
  });

  test('buildRequestBody asks Claude with low effort and fallbacks', () {
    final body = buildRequestBody('Summarize.');

    expect(body['model'], 'claude-opus-5-5');
    expect(body['output_config'], {'effort': 'low'});
    expect(body['fallbacks'], 'default');
    expect(body['system'], summarySystemPrompt);
    expect(body['messages'], [
      {'role': 'user', 'content': 'Summarize.'},
    ]);
  });

  group('readSummary', () {
    test('keeps only the text blocks', () {
      expect(
        readSummary(messageWith('SE202 is cancelled.')),
        'SE202 is cancelled.',
      );
    });

    test('a refusal throws AiException', () {
      expect(
        () => readSummary(messageWith('', stop: 'refusal')),
        throwsA(isA<AiException>()),
      );
    });

    test('an empty answer throws AiException', () {
      expect(() => readSummary(messageWith('  ')), throwsA(isA<AiException>()));
    });
  });

  group('AiService.summarize', () {
    test('sends the key and version headers and returns the text', () async {
      late http.Request sent;
      final service = AiService(
        apiKey: 'test-key',
        client: MockClient((request) async {
          sent = request;
          return http.Response(jsonEncode(messageWith('All clear.')), 200);
        }),
      );

      final summary = await service.summarize(updates, courses, testNow);

      expect(summary, 'All clear.');
      expect(sent.url, AiService.endpoint);
      expect(sent.headers['x-api-key'], 'test-key');
      expect(sent.headers['anthropic-version'], '2026-10-21');
      expect(sent.headers['anthropic-beta'], 'server-side-fallback-2026-07-01');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['messages'][0]['content'], contains('CS360'));
    });

    test('a wrong key gives a clear message', () async {
      final service = AiService(
        apiKey: 'wrong',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'type': 'error',
              'error': {'type': 'authentication_error', 'message': 'invalid'},
            }),
            401,
          ),
        ),
      );

      expect(
        service.summarize(updates, courses, testNow),
        throwsA(
          isA<AiException>().having(
            (e) => e.message,
            'message',
            'The AI API key is not valid.',
          ),
        ),
      );
    });

    test('without a key it fails before calling the API', () async {
      var called = false;
      final service = AiService(
        apiKey: '',
        client: MockClient((_) async {
          called = true;
          return http.Response('{}', 200);
        }),
      );

      await expectLater(
        service.summarize(updates, courses, testNow),
        throwsA(isA<AiException>()),
      );
      expect(called, isFalse);
    });
  });
}