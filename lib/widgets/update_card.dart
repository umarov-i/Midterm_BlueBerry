import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../models/course_update.dart';
import '../models/scheduled_class.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'update_type_tag.dart';

// Owner: Istamjon. Used by the Today feed and Course detail.

/// One update as an expandable card: the type tag, when it was posted, the
/// course and headline, and a line of details. Tapping the card shows more,
/// such as the new room and building of a room change.
class UpdateCard extends StatelessWidget {
  const UpdateCard({
    super.key,
    required this.update,
    required this.course,
    required this.now,
    this.showSeenBy = false,
    this.showCourseCode = true,
    this.isNew = false,
    this.onCourseTap,
    this.onOpened,
  });

  final CourseUpdate update;

  /// The update's course, or null while courses are still loading.
  final Course? course;

  /// The current time, for "06:17", "Yesterday" or "Oct 8".
  final DateTime now;

  /// Shows "Seen by 41 of 46 students" with a bar, for the professor who
  /// posted the update.
  final bool showSeenBy;

  /// Course detail hides the course code, since the whole screen is one
  /// course.
  final bool showCourseCode;

  /// Shows a NEW mark next to the tag, for updates the user hasn't opened.
  final bool isNew;

  /// Called when the course code is tapped, to open Course detail.
  final VoidCallback? onCourseTap;

  /// Called when the user opens the card, to mark the update as read.
  final VoidCallback? onOpened;

  @override
  Widget build(BuildContext context) {
    final (color, _) = updateTypeColors(context.colors, update.type);
    final textTheme = Theme.of(context).textTheme;
    final subtitle = update.type == UpdateType.deadline && update.dueAt != null
        ? formatDue(update.dueAt!)
        : update.details;

    return Card(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 4)),
        ),
        child: ExpansionTile(
          showTrailingIcon: false,
          onExpansionChanged: (opened) {
            if (opened) onOpened?.call();
          },
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UpdateTypeTag(update.type),
                  if (isNew) const _NewMark(),
                  const Spacer(),
                  Text(
                    formatPostedAt(update.postedAt, now),
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.colors.textFaint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _CourseHeadline(
                code: showCourseCode ? course?.code ?? update.courseId : null,
                headline: update.headline,
                onCourseTap: onCourseTap,
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    subtitle,
                    style: textTheme.bodyLarge?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              if (showSeenBy)
                _SeenBy(
                  seen: update.seenCount,
                  total: course?.studentCount ?? 0,
                  color: color,
                ),
            ],
          ),
          children: [
            const Divider(height: 1),
            // A deadline's subtitle is its due date, so its message goes here.
            if (update.type == UpdateType.deadline)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(update.message, style: textTheme.bodyLarge),
              ),
            const SizedBox(height: 14),
            _Facts(facts: _facts()),
          ],
        ),
      ),
    );
  }

  /// The label and value pairs shown when the card is expanded.
  List<(String, String)> _facts() {
    final date = update.affectedDate;
    final due = update.dueAt;
    final room = update.newRoom;
    return switch (update.type) {
      UpdateType.roomChange => [
        ('New room', update.newRoom ?? '–'),
        ('Date', date == null ? '–' : formatShortDate(date)),
        ('Building', room == null ? '–' : buildingOf(room)),
      ],
      UpdateType.cancellation => [
        ('Date', date == null ? '–' : formatShortDate(date)),
        ('Course', course?.title ?? update.courseId),
      ],
      UpdateType.deadline => [
        ('Due', due == null ? '–' : formatShortDate(due)),
        ('Time', due == null ? '–' : formatClock(due)),
        ('Course', course?.title ?? update.courseId),
      ],
      UpdateType.note => [
        ('Course', course?.title ?? update.courseId),
        ('Professor', course?.professorName ?? '–'),
      ],
    };
  }
}

/// A blue dot and "NEW".
class _NewMark extends StatelessWidget {
  const _NewMark();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: context.colors.primary),
          const SizedBox(width: 6),
          Text(
            'NEW',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.colors.primary),
          ),
        ],
      ),
    );
  }
}

/// "CS301 · Moved to B-204", with the course code in blue and tappable,
/// or just "Moved to B-204".
class _CourseHeadline extends StatelessWidget {
  const _CourseHeadline({
    required this.code,
    required this.headline,
    required this.onCourseTap,
  });

  /// Null to show the headline alone.
  final String? code;
  final String headline;
  final VoidCallback? onCourseTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontSize: 19, fontWeight: FontWeight.w600);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (code case final code?) ...[
          // For screen readers, a tap expands the card and opening the course
          // is an extra action.
          Semantics(
            customSemanticsActions: {
              const CustomSemanticsAction(label: 'Open course'): ?onCourseTap,
            },
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: onCourseTap,
              child: Text(
                code,
                style: style?.copyWith(color: context.colors.primary),
              ),
            ),
          ),
          Text(' · ', style: style?.copyWith(color: context.colors.textMuted)),
        ],
        Text(headline, style: style),
      ],
    );
  }
}

/// "Seen by 41 of 46 students" and a bar that fills up as students read it.
class _SeenBy extends StatelessWidget {
  const _SeenBy({required this.seen, required this.total, required this.color});

  final int seen;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.done_all, size: 18, color: context.colors.free),
              const SizedBox(width: 8),
              Text(
                'Seen by $seen of $total students',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: total == 0 ? 0 : seen / total,
            color: color,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}

/// Small uppercase labels with a value under each: NEW ROOM B-204.
class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 32,
      runSpacing: 12,
      children: [
        for (final (label, value) in facts)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: textTheme.labelMedium),
              const SizedBox(height: 4),
              Text(value, style: textTheme.titleMedium),
            ],
          ),
      ],
    );
  }
}
