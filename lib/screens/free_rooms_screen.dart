import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../providers/clock_provider.dart';
import '../providers/free_rooms_provider.dart';
import '../providers/timetable_provider.dart';
import '../providers/updates_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/async_value_view.dart';

// Screen 6 · Free rooms. Owner: Sardor.
// Classrooms free right now, and for how long.
// Figma: "6. Free rooms — Student · Any time", "· 1 h+", "· 2 h+".

class FreeRoomsScreen extends ConsumerStatefulWidget {
  const FreeRoomsScreen({super.key});

  @override
  ConsumerState<FreeRoomsScreen> createState() => _FreeRoomsScreenState();
}

class _FreeRoomsScreenState extends ConsumerState<FreeRoomsScreen> {
  /// The chips and the minimum free minutes each one stands for.
  static const _filters = {'Any time': 0, '1 h+': 60, '2 h+': 120};

  /// The selected chip's minutes. The only local state here.
  int _minMinutes = 0;

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(freeRoomsProvider(_minMinutes));
    final now = ref.watch(clockProvider)();
    final textTheme = Theme.of(context).textTheme;
    final count = rooms.value?.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Free rooms', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                [
                  'Right now',
                  formatClock(now),
                  if (count != null) '$count free',
                ].join(' · '),
                style: textTheme.bodyLarge?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (final MapEntry(key: label, value: minutes)
                      in _filters.entries)
                    ChoiceChip(
                      label: Text(label),
                      selected: _minMinutes == minutes,
                      onSelected: (_) => setState(() => _minMinutes = minutes),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: AsyncValueView(
                  value: rooms,
                  onRetry: () {
                    ref.invalidate(roomsProvider);
                    ref.invalidate(timetableProvider);
                    ref.invalidate(updatesProvider);
                  },
                  isEmpty: (list) => list.isEmpty,
                  emptyMessage: 'No free rooms right now',
                  emptyIcon: Icons.meeting_room_outlined,
                  builder: (list) => _RoomGrid(rooms: list),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two room cards per row, with the color legend under them.
class _RoomGrid extends StatelessWidget {
  const _RoomGrid({required this.rooms});

  final List<FreeRoom> rooms;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              // Room for a label on two lines, also with larger system text.
              mainAxisExtent: 32 + MediaQuery.textScalerOf(context).scale(112),
            ),
            itemCount: rooms.length,
            itemBuilder: (context, index) => _RoomCard(
              key: ValueKey(rooms[index].room.name),
              free: rooms[index],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: _Legend(),
        ),
      ],
    );
  }
}

/// "MATH207 / MATH · 30 seats / Free until 14:30". Green when free for
/// an hour or more, amber for less.
class _RoomCard extends StatelessWidget {
  const _RoomCard({super.key, required this.free});

  final FreeRoom free;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (color, background) = free.isLong
        ? (context.colors.free, context.colors.freeSoft)
        : (context.colors.roomChange, context.colors.roomChangeSoft);
    final room = free.room;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.room, arguments: room.name),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(room.name, style: textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                '${room.building} · ${room.seats} seats',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium,
              ),
              const Spacer(),
              Text(
                free.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    Widget item(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 8),
        Text(text, style: style),
      ],
    );
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        item(context.colors.free, '1 hour or more'),
        item(context.colors.roomChange, 'Less than 1 hour'),
      ],
    );
  }
}
