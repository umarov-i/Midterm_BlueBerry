# lib/

All Dart code of the BlueBerry app. Code is split by responsibility: data classes, where data comes from, shared state, screens, reusable widgets and theme each live in their own folder.

## Files

- `main.dart`: entry point. Opens `shared_preferences`, then runs the app inside Riverpod's `ProviderScope` with the phone storage plugged in.
- `app.dart`: `BlueBerryApp` (the `MaterialApp`) and `AppRoutes`, the named routes every screen navigates with. Routes that take an argument (`/course`, `/room`) pass it to the screen's constructor. A user saved on the phone starts on Home instead of Login. The app uses the light or the dark theme as `themeModeProvider` says, and sets the status bar icons to match.

## Folders

- `models/`: plain data classes such as `AppUser`, `CourseUpdate` and `TimetableSlot`
- `data/`: where campus data comes from: the sample data, or the REST API
- `services/`: code that talks to the outside world: the REST API client, the AI summary and the phone storage
- `providers/`: Riverpod providers that hold state and do the filtering, sorting and time math
- `screens/`: one file per screen, plus the home shell with the bottom navigation bar
- `widgets/`: widgets that more than one screen uses, such as the update card
- `utils/`: small pure functions: date formatting and form validators
- `theme/`: `AppColors` (the light and dark colors) and the light and dark `ThemeData`

## Flow

`main.dart` starts `BlueBerryApp`, which opens Login, or Home when a user is saved. After sign-in, Login replaces itself with the home shell, which has three tabs: Today, Deadlines and Rooms. Course detail, Room schedule and Post update open on top with `Navigator.pushNamed`. Post update returns the new update with `Navigator.pop`, and the Today feed saves it through `updatesProvider`.

Data goes one way: `data/` or `services/` → `providers/` → `screens/`. Screens never call the API or storage themselves.

## Dependencies

`screens/` uses `providers/`, `widgets/`, `models/`, `utils/`, `theme/` and the routes in `app.dart`. `providers/` uses `data/`, `services/`, `models/` and `utils/`. `data/` and `services/` use `models/`. `models/`, `utils/` and `theme/` use no other app folder. `test/` and `backend/` import from here.
