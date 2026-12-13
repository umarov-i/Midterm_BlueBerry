import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/course_update.dart';
import '../providers/auth_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/deadlines_provider.dart';
import '../providers/updates_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/async_value_view.dart';
import '../widgets/section_label.dart';

// Screen 4 · Deadlines. Owner: Asadxon.
// Every upcoming deadline, soonest first, with a course filter.
// Figma: "4. Deadlines — Student · All" and the other filters, both roles.

class DeadlinesScreen extends ConsumerStatefulWidget {
  const DeadlinesScreen({super.key});

  @override
  ConsumerState<DeadlinesScreen> createState() => _DeadlinesScreenState();
}

class _DeadlinesScreenState extends ConsumerState<DeadlinesScreen> {
  /// The selected course chip, or null for All. The only local state here.
  String? _courseId;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final deadlines = ref.watch(deadlinesProvider(_courseId));
    final now = ref.watch(clockProvider)();
    final textTheme = Theme.of(context).textTheme;
    final count = deadlines.value?.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Deadlines', style: textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    count == null
                        ? 'Soonest first'
                        : '$count upcoming · soonest first',
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _CourseChips(
              courseIds: user?.courseIds ?? const [],
              selected: _courseId,
              onSelected: (id) => setState(() => _courseId = id),
            ),
            Expanded(
              child: AsyncValueView(
                value: deadlines,
                onRetry: () => ref.invalidate(updatesProvider),
                isEmpty: (list) => list.isEmpty,
                emptyMessage: 'No upcoming deadlines',
                emptyIcon: Icons.event_available_outlined,
                builder: (list) =>
                    _DeadlineList(groups: groupByWeek(list, now), now: now),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// All, then one chip per course of the user.
class _CourseChips extends StatelessWidget {
  const _CourseChips({
    required this.courseIds,
    required this.selected,
    required this.onSelected,
  });

  final List<String> courseIds;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final id in [null, ...courseIds])
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: FilterChip(
                label: Text(id ?? 'All'),
                selected: selected == id,
                onSelected: (_) => onSelected(id),
              ),
            ),
        ],
      ),
    );
  }
}

/// Section labels and deadline cards in one lazily built list.
class _DeadlineList extends StatelessWidget {
  const _DeadlineList({required this.groups, required this.now});

  final List<DeadlineGroup> groups;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    // One row per section label and one per deadline, so ListView.builder
    // can build them all the same way.
    final rows = <Object>[
      for (final group in groups) ...[group.label, ...group.deadlines],
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is String) return SectionLabel(row);
        final deadline = row as CourseUpdate;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _DeadlineCard(
            key: ValueKey(deadline.id),
            deadline: deadline,
            now: now,
          ),
        );
      },
    );
  }
}

/// "DEC 15 | Lab 3 submission / CS301 · Tue 18:00 | 1 day left".
class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({super.key, required this.deadline, required this.now});

  final CourseUpdate deadline;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final due = deadline.dueAt!;
    final urgency = urgencyOf(due, now);
    final (pillText, pillBackground) = switch (urgency) {
      Urgency.urgent => (AppColors.cancelled, AppColors.cancelledSoft),
      Urgency.soon => (AppColors.roomChange, AppColors.roomChangeSoft),
      Urgency.later => (AppColors.textMuted, AppColors.surfaceRaised),
    };

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: urgency == Urgency.urgent
              ? AppColors.cancelled
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.course,
          arguments: deadline.courseId,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _DateBox(date: due),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(deadline.headline, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: deadline.courseId,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' · ${shortWeekday(due.weekday)} ${formatClock(due)}',
                          ),
                        ],
                      ),
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: pillBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    daysLeftLabel(due, now),
                    style: textTheme.bodyMedium?.copyWith(
                      color: pillText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The month and day in a small square: "DEC" over "15".
class _DateBox extends StatelessWidget {
  const _DateBox({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(monthShort(date).toUpperCase(), style: textTheme.labelMedium),
          Text('${date.day}', style: textTheme.titleLarge),
        ],
      ),
    );
  }
}
