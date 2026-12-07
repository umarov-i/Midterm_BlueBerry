# lib/

All Dart code of the BlueBerry app. Code is split by responsibility: data classes, shared state, screens and theme each live in their own folder.

## Files

- `main.dart`: entry point. Wraps the app in Riverpod's `ProviderScope` and runs it.
- `app.dart`: `BlueBerryApp` (the `MaterialApp`) and `AppRoutes`, the named routes every screen navigates with. Routes that take an argument (`/course`, `/room`) pass it to the screen's constructor.

## Folders

- `models/`: plain data classes such as `AppUser`
- `providers/`: Riverpod providers that hold state shared between screens
- `screens/`: one file per screen, plus the home shell with the bottom navigation bar
- `theme/`: `AppColors` and the dark `ThemeData`

## Flow

`main.dart` starts `BlueBerryApp` on the Login route. After sign-in, Login replaces itself with the home shell, which has three tabs: Today, Deadlines and Rooms. Course detail, Room schedule and Post update open on top with `Navigator.pushNamed`. Post update returns the new update with `Navigator.pop`.

## Dependencies

`screens/` uses `providers/`, `models/`, `theme/` and the routes in `app.dart`. `providers/` uses `models/`. `models/` and `theme/` use no other app folder. `test/` imports from here.
