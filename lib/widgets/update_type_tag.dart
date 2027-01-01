import 'package:material_ui/material_ui.dart';

import '../models/course_update.dart';
import '../theme/app_theme.dart';

// Owner: Elshod.

/// The colored tag on update cards: CANCELLED, ROOM CHANGE, DEADLINE, NOTE.
class UpdateTypeTag extends StatelessWidget {
  const UpdateTypeTag(this.type, {super.key});

  final UpdateType type;

  @override
  Widget build(BuildContext context) {
    final (color, background) = updateTypeColors(context.colors, type);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          type.label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ),
    );
  }
}

/// The text color and background color for an update type, from [colors], the
/// current theme's set. Update cards use the text color for their left border
/// too.
(Color, Color) updateTypeColors(AppColors colors, UpdateType type) {
  return switch (type) {
    UpdateType.cancellation => (colors.cancelled, colors.cancelledSoft),
    UpdateType.roomChange => (colors.roomChange, colors.roomChangeSoft),
    UpdateType.deadline => (colors.deadline, colors.deadlineSoft),
    UpdateType.note => (colors.note, colors.noteSoft),
  };
}
