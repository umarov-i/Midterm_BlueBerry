import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/app_user.dart';
import '../models/course_update.dart';
import '../models/scheduled_class.dart';
import '../providers/auth_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/courses_provider.dart';
import '../providers/seen_updates_provider.dart';
import '../providers/timetable_provider.dart';
import '../providers/today_provider.dart';
import '../providers/updates_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ai_summary_card.dart';
import '../widgets/async_value_view.dart';
import '../widgets/section_label.dart';
import '../widgets/theme_mode_button.dart';
import '../widgets/update_card.dart';

// Screen 2 · Today feed. Owner: Istamjon.
// Today's classes and recent updates for the user's courses, newest first.
// Figma: "2. Today — Student", "2b. Today — Professor",
// "2c. Today — Professor (after posting)".

class TodayFeedScreen extends ConsumerWidget {
  const TodayFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final feed = ref.watch(todayFeedProvider);
    final isProfessor = user?.isProfessor ?? false;

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: feed,
          onRetry: () {
            ref.invalidate(timetableProvider);
            ref.invalidate(updatesProvider);
            ref.invalidate(coursesProvider);
          },
          builder: (feed) => _FeedList(feed: feed, user: user),
        ),
      ),
      floatingActionButton: isProfessor
          ? FloatingActionButton(
              tooltip: 'Post update',
              onPressed: () => _postUpdate(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  /// Opens Post update and saves the update it returns.
  Future<void> _postUpdate(BuildContext context, WidgetRef ref) async {
    final result = await Navigator.pushNamed(context, AppRoutes.post);
    if (result is! CourseUpdate || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(updatesProvider.notifier).add(result);
      messenger.showSnackBar(
        SnackBar(content: Text('Posted to ${result.courseId}')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't post the update. Try again.")),
      );
    }
  }
}

/// The header, today's classes, then one card per update.
class _FeedList extends ConsumerWidget {
  const _FeedList({required this.feed, required this.user});

  final TodayFeed feed;
  final AppUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final courses = ref.watch(coursesByIdProvider).value ?? const {};
    final isProfessor = user?.isProfessor ?? false;
    final updates = feed.updates;
    final seen = ref.watch(seenUpdatesProvider);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      // The header, then the updates, or one empty message instead of them.
      itemCount: 1 + (updates.isEmpty ? 1 : updates.length),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _Header(
            feed: feed,
            user: user,
            now: now,
            onSignOut: () => _signOut(context, ref),
          );
        }
        if (updates.isEmpty) {
          return const EmptyState(
            message: 'No updates this week',
            icon: Icons.notifications_none,
          );
        }
        final update = updates[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: UpdateCard(
            key: ValueKey(update.id),
            update: update,
            course: courses[update.courseId],
            now: now,
            showSeenBy: isProfessor,
            // Professors wrote their posts, so only students get New marks.
            isNew: !isProfessor && !seen.contains(update.id),
            onOpened: () =>
                ref.read(seenUpdatesProvider.notifier).markSeen(update.id),
            onCourseTap: () => Navigator.pushNamed(
              context,
              AppRoutes.course,
              arguments: update.courseId,
            ),
          ),
        );
      },
    );
  }

  /// Forgets the saved user and goes back to Login, with nothing to go
  /// back to.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.feed,
    required this.user,
    required this.now,
    required this.onSignOut,
  });

  final TodayFeed feed;
  final AppUser? user;
  final DateTime now;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isProfessor = user?.isProfessor ?? false;
    final weekday = weekdayName(now.weekday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isProfessor ? '$weekday · Professor' : weekday,
                    style: textTheme.bodyLarge?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Today, ${formatMonthDay(now)}',
                    style: textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            if (user != null) _Avatar(user: user!),
            const ThemeModeButton(),
            IconButton(
              tooltip: 'Sign out',
              color: context.colors.textMuted,
              icon: const Icon(Icons.logout),
              onPressed: onSignOut,
            ),
          ],
        ),
        if (!isProfessor && feed.changeCount > 0) ...[
          const SizedBox(height: 20),
          _ChangesBanner(count: feed.changeCount),
        ],
        const SizedBox(height: 16),
        const AiSummaryCard(),
        SectionLabel(isProfessor ? 'Your classes today' : "Today's classes"),
        _ClassesRow(classes: feed.classes),
        SectionLabel(isProfessor ? 'Your posts' : 'Updates'),
      ],
    );
  }
}

/// Initials in a circle: blue for students, green for professors.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final professor = user.isProfessor;
    return CircleAvatar(
      radius: 28,
      backgroundColor: professor
          ? context.colors.freeSoft
          : context.colors.primarySoft,
      child: Text(
        user.initials,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// "● 2 changes to your classes today".
class _ChangesBanner extends StatelessWidget {
  const _ChangesBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Icon(Icons.circle, size: 10, color: context.colors.roomChange),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: count == 1 ? '1 change' : '$count changes',
                      style: TextStyle(
                        color: context.colors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(text: ' to your classes today'),
                  ],
                ),
                style: textTheme.bodyLarge?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's classes as small cards in a row that scrolls sideways.
class _ClassesRow extends StatelessWidget {
  const _ClassesRow({required this.classes});

  final List<ScheduledClass> classes;

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return Text(
        'No classes today',
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: context.colors.textMuted),
      );
    }
    // A user has only a few classes a day, so a Row is enough here.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final scheduled in classes)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _ClassCard(scheduled: scheduled),
            ),
        ],
      ),
    );
  }
}

/// "13:00 / PHYS110 / → B-204". A moved class is amber, a cancelled one is
/// crossed out.
class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.scheduled});

  final ScheduledClass scheduled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cancelled = scheduled.isCancelled;
    final moved = scheduled.isMoved;

    final (status, statusColor) = cancelled
        ? ('Cancelled', context.colors.cancelled)
        : moved
        ? ('→ ${scheduled.room}', context.colors.roomChange)
        : (scheduled.room, context.colors.textMuted);

    return Material(
      color: moved ? context.colors.roomChangeSoft : context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: moved ? context.colors.roomChange : context.colors.border,
          width: moved ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.course,
          arguments: scheduled.courseId,
        ),
        child: Container(
          constraints: const BoxConstraints(minWidth: 120),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatMinuteOfDay(scheduled.startMinute),
                style: textTheme.bodyMedium?.copyWith(
                  color: cancelled
                      ? context.colors.textFaint
                      : context.colors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                scheduled.courseId,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cancelled
                      ? context.colors.textFaint
                      : context.colors.text,
                  decoration: cancelled ? TextDecoration.lineThrough : null,
                  decorationColor: context.colors.textFaint,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                status,
                style: textTheme.bodyLarge?.copyWith(
                  color: statusColor,
                  fontWeight: moved ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
