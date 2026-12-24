import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/auth_provider.dart';
import 'screens/course_detail_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/post_update_screen.dart';
import 'screens/room_schedule_screen.dart';
import 'theme/app_theme.dart';

// Owner: Mardon.

/// Route names. Always navigate with these, never with a typed string.
abstract final class AppRoutes {
  static const login = '/login';

  /// Home shell with the Today, Deadlines and Rooms tabs.
  static const home = '/home';

  /// Argument: `String courseId`, e.g. `'CS301'`.
  static const course = '/course';

  /// Returns the new `CourseUpdate` with `Navigator.pop(context, update)`.
  /// Read it as: `final result = await Navigator.pushNamed(context, AppRoutes.post);`
  /// then `if (result is CourseUpdate) ...`.
  static const post = '/post';

  /// Argument: `String room`, e.g. `'UCA204'`.
  static const room = '/room';
}

class BlueBerryApp extends ConsumerWidget {
  const BlueBerryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read once, not watched: a user saved on the phone opens Home. After
    // that, Login and Sign out navigate on their own.
    final signedIn = ref.read(authProvider) != null;

    return MaterialApp(
      title: 'BlueBerry',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: signedIn ? AppRoutes.home : AppRoutes.login,
      onGenerateRoute: onGenerateRoute,
    );
  }

  /// Builds the screen for a route name. Routes that take an argument pass it
  /// to the screen's constructor. Tests reuse this to open single screens.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final Widget? screen = switch (settings.name) {
      AppRoutes.login => const LoginScreen(),
      AppRoutes.home => const HomeShell(),
      AppRoutes.post => const PostUpdateScreen(),
      AppRoutes.course => CourseDetailScreen(
        courseId: settings.arguments as String,
      ),
      AppRoutes.room => RoomScheduleScreen(room: settings.arguments as String),
      _ => null,
    };
    if (screen == null) return null;
    return MaterialPageRoute(settings: settings, builder: (_) => screen);
  }
}
