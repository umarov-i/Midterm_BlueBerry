# BlueBerry · NewUU Campus Updates

Flutter app for the Mobile Programming final project, Team BlueBerry.

## What the app does

At NewUU, class updates are spread across Telegram channels, Hero Study and the EduPage timetable, so students miss room changes, cancellations and deadlines. BlueBerry puts them in one feed.

- **Students** sign in and see today's classes and the week's updates for their courses (room change, cancellation, deadline, note), newest first, with New marks on the ones they haven't opened. An AI summary sums up the day in two or three sentences. The Deadlines tab lists every upcoming deadline. The Rooms tab shows which classrooms are free right now and for how long.
- **Professors** post a typed update to one of their courses. It appears at the top of the feed, on Course detail and on Deadlines, and they see how many students have read it.
- **Everyone** can switch between a light and a dark theme with the theme button on Login and on the Today feed, or let the app follow the phone's setting (the default).

Screens: Login, Today feed, Course detail, Deadlines, Post update, Free rooms, Room schedule.

| Requirement | How BlueBerry meets it |
|---|---|
| REST API | `backend/server.dart` serves courses, rooms, timetable and updates; the app loads them with `http` and posts new updates (`lib/services/api_client.dart`) |
| AI model | The "Summarize today" card asks the Claude API for a summary of the day's updates (`lib/services/ai_service.dart`) |
| Data kept after a restart | The signed-in user, the opened updates and the picked theme are saved with `shared_preferences` (`lib/services/storage_service.dart`) |

## Team

| Member | Role | Screens/features they coded |
|---|---|---|
| Mardon Hazratov | Team lead | Login, home shell and navigation, sample data and repository, shared providers, sign-in, REST API (server and client), theme switch |
| Umarov Istamjon | Developer | Today feed, update card, Course detail, documentation and Figma export |
| Usmonov Muhammad Asadxon | Developer | Data models, Deadlines, deadline card, saved sign-in and theme, Sign out and New marks |
| Xushvaqtov Elshod | Developer | App theme (light and dark) and shared widgets, Post update, AI summary |
| Erkinov Sardor | Developer | Free rooms, Room schedule |

## Run it

Everyone uses Flutter 3.50 stable or newer (`flutter upgrade`), because the project imports Material from `package:material_ui`.

```sh
flutter pub get
flutter run
```

This runs on the built-in sample data and needs no network.

The app runs on Android, iOS, macOS, Windows, Linux and in Chrome. Each desktop app is built on its own system:

| Platform | Needs | Run | Build |
|---|---|---|---|
| macOS | A Mac with Xcode (also for iOS) | `flutter run -d macos` | `flutter build macos` |
| Windows | Visual Studio with "Desktop development with C++" | `flutter run -d windows` | `flutter build windows` |
| Linux | `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev` | `flutter run -d linux` | `flutter build linux` |

The README.md in `macos/`, `windows/` and `linux/` says where each build ends up.

### With the REST API

Start the server in one terminal, from the project root:

```sh
dart run backend/server.dart
```

Then run the app with the server's address:

```sh
# Android emulator
flutter run --dart-define=API_URL=http://10.0.2.2:8080
# iOS simulator, desktop (macOS, Windows, Linux) or Chrome
flutter run --dart-define=API_URL=http://localhost:8080
# Real phone on the same Wi-Fi as the computer
flutter run --dart-define=API_URL=http://<computer's IP>:8080
```

See [backend/README.md](backend/README.md) for the endpoints.

### With the AI summary

The summary calls the Claude API, which needs an API key from the Claude Console (console.anthropic.com → API keys). Pass it when running:

```sh
flutter run --dart-define=AI_API_KEY=<your key>
```

Both settings can be combined in one command. **Never write the key in the code or commit it**: the repository is public, and anyone could use the key. Without a key, the card says that AI summaries are off.

The request turns on server-side fallbacks (`fallbacks: "default"`): if the model declines a request, the API retries it on another model in the same call. Summaries of course updates should not be declined, so this rarely matters.

### Check before every PR

```sh
flutter analyze
flutter test
```

## Project structure

| Folder | What's in it |
|---|---|
| `lib/` | App code: entry point, routes, and the folders below ([lib/README.md](lib/README.md)) |
| `lib/models/` | Data classes |
| `lib/data/` | Where data comes from: sample data or the REST API |
| `lib/services/` | REST API client, AI service, phone storage |
| `lib/providers/` | Riverpod state, filtering, sorting and time math |
| `lib/screens/` | One file per screen |
| `lib/widgets/` | Widgets that several screens share |
| `lib/utils/` | Formatters and form validators |
| `lib/theme/` | Colors and the light and dark themes |
| `backend/` | The REST API server |
| `test/` | Unit and widget tests |
| `android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/` | Platform projects generated by Flutter |
| `Midterm_BlueBerry/` | Proposal, slides and the Figma design as PNGs |

Every folder has its own README.md with one line per file.

## How we work

- One branch per issue: `feature/<what-it-adds>`, PR into `main`. Mardon merges.
- Pull `main` before you start each day.
- Edit the files you own. The owner is written at the top of each file. If you need to change someone else's file, agree with them first.
- Navigate with the names in `AppRoutes` (`lib/app.dart`).
- Take colors from `context.colors` or `Theme.of(context)` (`lib/theme/app_theme.dart`), not hardcoded values, so they work in the light and the dark theme.
- Keep logic in providers, not in widgets. Screens only display state and call providers.
- When you add or change a file, update the README.md of its folder.
- Commit small pieces several times a week from your own GitHub account. Weekly activity is graded, and code that arrives in one or two commits near the deadline gets 0 for Git activity.