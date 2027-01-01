import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course_update.dart';
import '../providers/clock_provider.dart';
import '../providers/course_detail_provider.dart';
import '../providers/courses_provider.dart';
import '../providers/timetable_provider.dart';
import '../providers/updates_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/async_value_view.dart';
import '../widgets/deadline_card.dart';
import '../widgets/update_card.dart';

// Screen 3 · Course detail. Owner: Istamjon.
// One course's update history and deadlines, in two tabs.
// Opened with: Navigator.pushNamed(context, AppRoutes.course, arguments: courseId)
// Figma: "3. CS301 · Updates", "3. CS301 · Deadlines" and the other courses.

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(courseDetailProvider(courseId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Course',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: context.colors.textMuted),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: detail,
          onRetry: () {
            ref.invalidate(coursesProvider);
            ref.invalidate(timetableProvider);
            ref.invalidate(updatesProvider);
          },
          builder: (detail) => DefaultTabController(
            length: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(detail: detail),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TabBar(
                    tabs: [
                      Tab(text: 'Updates  ${detail.updates.length}'),
                      Tab(text: 'Deadlines  ${detail.deadlines.length}'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _UpdatesTab(detail: detail),
                      _DeadlinesTab(deadlines: detail.deadlines),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Course code, title, professor and the weekly class times.
class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final CourseDetail detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final course = detail.course;
    final schedule = detail.scheduleText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course?.code ?? detail.courseId,
            style: textTheme.titleMedium?.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          if (course != null) ...[
            const SizedBox(height: 4),
            Text(course.title, style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Prof. ${course.professorName}',
              style: textTheme.bodyLarge?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
          if (schedule != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.colors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.schedule,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(schedule, style: textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            detail.roomText ?? '',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UpdatesTab extends ConsumerWidget {
  const _UpdatesTab({required this.detail});

  final CourseDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updates = detail.updates;
    if (updates.isEmpty) {
      return const EmptyState(
        message: 'No updates yet',
        icon: Icons.notifications_none,
      );
    }
    final now = ref.watch(clockProvider)();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: updates.length,
      itemBuilder: (context, index) {
        final update = updates[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: UpdateCard(
            key: ValueKey(update.id),
            update: update,
            course: detail.course,
            now: now,
            showCourseCode: false,
          ),
        );
      },
    );
  }
}

class _DeadlinesTab extends ConsumerWidget {
  const _DeadlinesTab({required this.deadlines});

  final List<CourseUpdate> deadlines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (deadlines.isEmpty) {
      return const EmptyState(
        message: 'No deadlines',
        icon: Icons.event_available_outlined,
      );
    }
    final now = ref.watch(clockProvider)();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: deadlines.length,
      itemBuilder: (context, index) {
        final deadline = deadlines[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DeadlineCard(
            key: ValueKey(deadline.id),
            deadline: deadline,
            now: now,
            showCourse: false,
          ),
        );
      },
    );
  }
}
