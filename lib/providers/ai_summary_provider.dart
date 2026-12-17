import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/course_update.dart';
import '../services/ai_service.dart';
import '../utils/formatters.dart';
import 'auth_provider.dart';
import 'clock_provider.dart';
import 'courses_provider.dart';
import 'today_provider.dart';

// Owner: Elshod. State of the AI summary card on the Today feed.

/// The service that calls the AI API. Tests replace it with one that uses
/// a MockClient.
final aiServiceProvider = Provider<AiService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return AiService(apiKey: aiApiKey, client: client);
});

/// The AI summary, which costs an API call, so it only loads when the user
/// taps "Summarize today":
/// - `AsyncData(null)`: not asked for yet
/// - loading, or an error with Retry
/// - `AsyncData('')`: nothing to summarize ("Nothing changed today")
/// - `AsyncData(text)`: the summary
final aiSummaryProvider = AsyncNotifierProvider<AiSummaryNotifier, String?>(
  AiSummaryNotifier.new,
);

class AiSummaryNotifier extends AsyncNotifier<String?> {
  @override
  String? build() {
    // Start over when another user signs in.
    ref.watch(authProvider);
    return null;
  }

  Future<void> summarize() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final now = ref.read(clockProvider)();
      final feed = await ref.read(todayFeedProvider.future);
      final courses = await ref.read(coursesByIdProvider.future);
      final updates = updatesToSummarize(feed.updates, now);
      if (updates.isEmpty) return '';
      return ref.read(aiServiceProvider).summarize(updates, courses, now);
    });
  }
}

/// The updates worth a summary: those posted or taking effect today, and
/// deadlines due in the next 3 days.
List<CourseUpdate> updatesToSummarize(
  List<CourseUpdate> updates,
  DateTime now,
) {
  bool isToday(DateTime? time) => time != null && isSameDay(time, now);
  bool dueSoon(DateTime? due) {
    if (due == null || due.isBefore(now)) return false;
    return daysBetween(now, due) <= 3;
  }

  return [
    for (final update in updates)
      if (isToday(update.postedAt) ||
          isToday(update.affectedDate) ||
          dueSoon(update.dueAt))
        update,
  ];
}