import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/course.dart';
import '../models/course_update.dart';
import '../utils/formatters.dart';

// Owner: Elshod. Asks a cloud AI model (Claude, by Anthropic) for a short
// summary of the day's updates.

/// The API key, given when running the app:
/// `flutter run --dart-define=AI_API_KEY=sk-ant-...`.
/// Never write the key in the code: the repository is public.
const aiApiKey = String.fromEnvironment('AI_API_KEY');

/// Thrown when there is no summary to show. [message] is shown to the user.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => 'AiException: $message';
}

/// Calls the Claude Messages API over HTTP. Dart has no official Anthropic
/// SDK, so the request is built by hand.
class AiService {
  AiService({required this.apiKey, required this.client});

  final String apiKey;

  /// Sends the request. Tests pass a MockClient here.
  final http.Client client;

  static final endpoint = Uri.parse('https://api.anthropic.com/v1/messages');
  static const model = 'claude-opus-5-5';

  /// The model thinks before it answers, so it needs a minute at most.
  static const timeout = Duration(seconds: 60);

  /// Returns a summary of [updates] in a few sentences.
  Future<String> summarize(
    List<CourseUpdate> updates,
    Map<String, Course> courses,
    DateTime now,
  ) async {
    if (apiKey.isEmpty) {
      throw const AiException(
        'AI summaries are off. Run the app with --dart-define=AI_API_KEY=...',
      );
    }

    final prompt = buildSummaryPrompt(updates, courses, now);
    final response = await client
        .post(
          endpoint,
          headers: {
            'content-type': 'application/json',
            'x-api-key': apiKey,
            'anthropic-version': '2026-10-21',
            // Lets "fallbacks" below retry a declined request on another
            // model, instead of returning no answer.
            'anthropic-beta': 'server-side-fallback-2026-07-01',
            // A browser blocks calls to other sites unless the API allows
            // it. Only needed when the app runs on the web.
            if (kIsWeb) 'anthropic-dangerous-direct-browser-access': 'true',
          },
          body: jsonEncode(buildRequestBody(prompt)),
        )
        .timeout(timeout);

    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AiException('The AI service sent an invalid answer.');
    }
    if (response.statusCode != 200) {
      throw AiException(_errorMessage(json, response.statusCode));
    }
    return readSummary(json as Map<String, dynamic>);
  }
}

/// What the model is told to do, separate from the day's data.
const summarySystemPrompt =
    'You write the daily summary in a university app that students and '
    'professors use to follow their courses. Using only the updates given, '
    'write two or three short sentences of plain text, without markdown or '
    'lists. Name each course by its code, such as CS301. Put class '
    'cancellations and room changes first, then deadlines with their day and '
    'time. Do not add advice or facts that are not in the updates.';

/// The day's updates as lines of text, one per update, for example:
/// "- PHYS110 room change: Moved to B-204 on Mon, Dec 14. Projector in A-101
/// is broken."
String buildSummaryPrompt(
  List<CourseUpdate> updates,
  Map<String, Course> courses,
  DateTime now,
) {
  final lines = [
    for (final update in updates) '- ${_describe(update, courses)}',
  ];
  return 'Today is ${weekdayName(now.weekday)}, ${formatMonthDay(now)}, '
      '${formatClock(now)}. Summarize these updates to my courses:\n'
      '${lines.join('\n')}';
}

String _describe(CourseUpdate update, Map<String, Course> courses) {
  final course = courses[update.courseId];
  final name = course == null
      ? update.courseId
      : '${update.courseId} (${course.title})';
  final affected = update.affectedDate;
  final due = update.dueAt;
  final when = switch (update.type) {
    UpdateType.deadline when due != null => ', ${formatDue(due)}',
    _ when affected != null => ' on ${formatShortDate(affected)}',
    _ => '',
  };
  // A note's headline is its first sentence, which already ends with a dot.
  final headline = update.headline.replaceFirst(RegExp(r'\.$'), '');
  return '$name ${update.type.label.toLowerCase()}: '
          '$headline$when. ${update.details}'
      .trim();
}

/// The JSON body of the Messages API request.
Map<String, dynamic> buildRequestBody(String prompt) {
  return {
    'model': AiService.model,
    // Room for the model's thinking as well as the short answer.
    'max_tokens': 16000,
    // A short summary needs little thinking, and low effort answers faster.
    'output_config': {'effort': 'low'},
    // If the model declines, the API retries on the model Anthropic
    // recommends, in the same call.
    'fallbacks': 'default',
    'system': summarySystemPrompt,
    'messages': [
      {'role': 'user', 'content': prompt},
    ],
  };
}

/// The text of a Messages API response. The answer can also hold thinking
/// and fallback blocks, so only the text blocks are kept.
String readSummary(Map<String, dynamic> json) {
  if (json['stop_reason'] == 'refusal') {
    throw const AiException("The AI couldn't summarize these updates.");
  }
  final blocks = (json['content'] as List?) ?? const [];
  final text = [
    for (final block in blocks.cast<Map<String, dynamic>>())
      if (block['type'] == 'text') block['text'] as String,
  ].join().trim();
  if (text.isEmpty) throw const AiException('The AI sent an empty summary.');
  return text;
}

/// Picks a message for the user from an error response such as
/// {"type": "error", "error": {"type": "authentication_error", ...}}.
String _errorMessage(Object? json, int status) {
  final error = json is Map ? json['error'] : null;
  final type = error is Map ? error['type'] : null;
  return switch ((status, type)) {
    (401, _) || (_, 'authentication_error') => 'The AI API key is not valid.',
    (429, _) => 'Too many summaries at once. Try again in a minute.',
    (529, _) || (_, 'overloaded_error') => 'The AI service is busy. Try again.',
    _ => 'The AI service failed ($status). Try again.',
  };
}