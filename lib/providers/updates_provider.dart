import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course_update.dart';
import 'repository_provider.dart';

// Owner: Mardon.

/// Every update on campus, newest first. Today feed, Course detail and
/// Deadlines all watch it, so a new post shows up on all three at once.
final updatesProvider =
    AsyncNotifierProvider<UpdatesNotifier, List<CourseUpdate>>(
      UpdatesNotifier.new,
    );

class UpdatesNotifier extends AsyncNotifier<List<CourseUpdate>> {
  @override
  Future<List<CourseUpdate>> build() {
    return ref.watch(campusRepositoryProvider).fetchUpdates();
  }

  /// Saves [update] and puts it at the top of the list.
  /// Throws if saving fails, so the screen can show an error.
  Future<void> add(CourseUpdate update) async {
    final saved = await ref.read(campusRepositoryProvider).postUpdate(update);
    final current = state.value ?? const <CourseUpdate>[];
    state = AsyncData([saved, ...current]);
  }
}
