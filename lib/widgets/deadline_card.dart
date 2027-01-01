import 'package:material_ui/material_ui.dart';

import '../models/course_update.dart';
import '../providers/deadlines_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

// Owner: Asadxon. Moved out of the Deadlines screen so Course detail can
// reuse it.

/// "DEC 15 | Lab 3 submission / CS301 · Tue 18:00 | 1 day left". The pill
/// and the border turn red or amber as the deadline gets close.
class DeadlineCard extends StatelessWidget {
  const DeadlineCard({
    super.key,
    required this.deadline,
    required this.now,
    this.showCourse = true,
    this.onTap,
  });

  final CourseUpdate deadline;

  /// The current time, for "1 day left".
  final DateTime now;

  /// Course detail hides the course code, since the whole screen is one
  /// course.
  final bool showCourse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final due = deadline.dueAt!;
    final urgency = urgencyOf(due, now);
    final (pillText, pillBackground) = switch (urgency) {
      Urgency.urgent => (
        context.colors.cancelled,
        context.colors.cancelledSoft,
      ),
      Urgency.soon => (
        context.colors.roomChange,
        context.colors.roomChangeSoft,
      ),
      Urgency.later => (context.colors.textMuted, context.colors.surfaceRaised),
    };

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: urgency == Urgency.urgent
              ? context.colors.cancelled
              : context.colors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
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
                          if (showCourse) ...[
                            TextSpan(
                              text: deadline.courseId,
                              style: TextStyle(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' · '),
                          ],
                          TextSpan(
                            text:
                                '${shortWeekday(due.weekday)} ${formatClock(due)}',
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
        color: context.colors.surfaceRaised,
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
