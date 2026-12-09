import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import 'repository_provider.dart';

// Owner: Mardon.

/// Every course on campus.
final coursesProvider = FutureProvider<List<Course>>(
  (ref) => ref.watch(campusRepositoryProvider).fetchCourses(),
);

/// Courses by id, so screens can show a course's code and title next to an
/// update: `coursesById['CS301']?.title`.
final coursesByIdProvider = FutureProvider<Map<String, Course>>((ref) async {
  final courses = await ref.watch(coursesProvider.future);
  return {for (final course in courses) course.id: course};
});
