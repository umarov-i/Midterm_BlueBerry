import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/theme_mode_provider.dart';
import '../theme/app_theme.dart';

// Owner: Mardon. On the Login screen and the Today feed.

/// An icon button that opens a menu to pick the theme: Light, Dark or System
/// default (the same as the phone). Its icon shows the current pick.
class ThemeModeButton extends ConsumerWidget {
  const ThemeModeButton({super.key});

  static const _choices = [
    (ThemeMode.light, Icons.light_mode_outlined, 'Light'),
    (ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
    (ThemeMode.system, Icons.brightness_auto_outlined, 'System default'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final (_, icon, _) = _choices.firstWhere((choice) => choice.$1 == mode);

    return PopupMenuButton<ThemeMode>(
      tooltip: 'Theme',
      initialValue: mode,
      icon: Icon(icon, color: context.colors.textMuted),
      onSelected: (picked) => ref.read(themeModeProvider.notifier).pick(picked),
      itemBuilder: (context) => [
        for (final (value, icon, label) in _choices)
          PopupMenuItem(
            value: value,
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Text(label),
              ],
            ),
          ),
      ],
    );
  }
}
