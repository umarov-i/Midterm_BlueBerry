import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../providers/clock_provider.dart';
import '../providers/courses_provider.dart';
import '../providers/room_schedule_provider.dart';
import '../providers/timetable_provider.dart';
import '../providers/updates_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/async_value_view.dart';

// Screen 7 · Room schedule. Owner: Sardor.
// One room's day, to see how long it stays free.
// Opened with: Navigator.pushNamed(context, AppRoutes.room, arguments: 'B-204')
// Figma: "7. Room — A-101", "7. Room — B-204" and the other rooms.

/// Height of one minute in the timeline, so a row's height shows its length.
const _pixelsPerMinute = 1.4;

class RoomScheduleScreen extends ConsumerWidget {
  const RoomScheduleScreen({super.key, required this.room});

  final String room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(roomScheduleProvider(room));
    final courses = ref.watch(coursesByIdProvider).value ?? const {};
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _Title(
          room: room,
          subtitle: [
            if (day.value?.room case final info?) ...[
              'Building ${info.building}',
              '${info.seats} seats',
            ],
            formatShortDate(now),
          ].join(' · '),
        ),
        toolbarHeight: 72,
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: day,
          onRetry: () {
            ref.invalidate(roomsProvider);
            ref.invalidate(timetableProvider);
            ref.invalidate(updatesProvider);
          },
          isEmpty: (day) => day.entries.every((entry) => entry.isFree),
          emptyMessage: 'No classes in this room today',
          emptyIcon: Icons.event_busy_outlined,
          builder: (day) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: _StatusCard(day: day),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: day.entries.length,
                  itemBuilder: (context, index) {
                    final entry = day.entries[index];
                    return _EntryRow(
                      entry: entry,
                      course: courses[entry.lesson?.courseId],
                      nowMinute: day.nowMinute,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.room, required this.subtitle});

  final String room;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(room, style: textTheme.headlineSmall),
        Text(subtitle, style: textTheme.bodyMedium),
      ],
    );
  }
}

/// "Free until 13:00 / 2 h 20 min from now / FREE NOW", or the class that
/// is running now.
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.day});

  final RoomDay day;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = day.current;
    final next = day.nextClassMinute;

    final String title;
    final String subtitle;
    if (current != null) {
      title = 'In use until ${formatMinuteOfDay(current.endMinute)}';
      subtitle =
          '${current.courseId} · ${formatDuration(current.endMinute - day.nowMinute)} left';
    } else if (next != null) {
      title = 'Free until ${formatMinuteOfDay(next)}';
      subtitle = '${formatDuration(next - day.nowMinute)} from now';
    } else {
      title = 'Free for the rest of the day';
      subtitle = 'No more classes here today';
    }
    final (color, background) = current == null
        ? (context.colors.free, context.colors.freeSoft)
        : (context.colors.cancelled, context.colors.cancelledSoft);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.colors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                current == null ? 'FREE NOW' : 'IN USE',
                style: textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The start time on the left and the class or free gap on the right. The
/// row that contains the current time gets a blue line across it.
class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.course,
    required this.nowMinute,
  });

  final RoomEntry entry;
  final Course? course;
  final int nowMinute;

  @override
  Widget build(BuildContext context) {
    final length = entry.endMinute - entry.startMinute;
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(84, length * _pixelsPerMinute),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  formatMinuteOfDay(entry.startMinute),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: context.colors.textFaint),
                ),
              ),
              Expanded(
                child: entry.isFree
                    ? _FreeBlock(entry: entry)
                    : _LessonBlock(entry: entry, course: course),
              ),
            ],
          ),
        ),
      ),
    );

    if (!entry.contains(nowMinute)) return row;

    // How far through this row the current time is, from 0 to 1.
    final progress = (nowMinute - entry.startMinute) / length;
    return Stack(
      children: [
        row,
        Positioned.fill(
          bottom: 8,
          child: Align(
            alignment: Alignment(0, progress * 2 - 1),
            child: const _NowLine(),
          ),
        ),
      ],
    );
  }
}

class _LessonBlock extends StatelessWidget {
  const _LessonBlock({required this.entry, required this.course});

  final RoomEntry entry;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lesson = entry.lesson!;
    final professor = course?.professorName.split(' ').last;
    final detail = lesson.isMoved
        ? 'moved here today'
        : professor == null
        ? course?.title ?? ''
        : 'Prof. $professor';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lesson.courseId, style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            '${formatTimeRange(entry.startMinute, entry.endMinute)} · $detail',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _FreeBlock extends StatelessWidget {
  const _FreeBlock({required this.entry});

  final RoomEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.freeSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.free),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Free',
            style: textTheme.titleMedium?.copyWith(color: context.colors.free),
          ),
          const SizedBox(height: 2),
          Text(
            '${formatTimeRange(entry.startMinute, entry.endMinute)} · free to study',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          if (entry.notes.isNotEmpty)
            Text(
              entry.notes.join(' · '),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}

/// A blue dot and line at the current time.
class _NowLine extends StatelessWidget {
  const _NowLine();

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('nowLine'),
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: context.colors.primary,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(child: Container(height: 2, color: context.colors.primary)),
      ],
    );
  }
}
