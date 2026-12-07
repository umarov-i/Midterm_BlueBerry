# BlueBerry · NewUU Campus Updates

Flutter app for the Mobile Programming final project, Team BlueBerry.

## What the app does

At NewUU, class updates are spread across Telegram channels, Hero Study and the EduPage timetable, so students miss room changes, cancellations and deadlines. BlueBerry puts them in one feed.

- **Students** sign in and see today's classes and every new update for their courses (room change, cancellation, deadline, note), newest first. The Deadlines tab lists every upcoming deadline. The Rooms tab shows which classrooms are free right now and for how long.
- **Professors** post a typed update to one of their courses, and it appears at the top of the feed.

Screens: Login, Today feed, Course detail, Deadlines, Post update, Free rooms, Room schedule.

## Team

| Member | Role | Screens/features they coded |
|---|---|---|
| Mardon Hazratov | Team lead | Login, home shell and navigation, sample data, shared providers, sign-in |
| Umarov Istamjon | Developer | Today feed, Course detail |
| Usmonov Muhammad Asadxon | Developer | Data models, Deadlines |
| Xushvaqtov Elshod | Developer | App theme, Post update |
| Erkinov Sardor | Developer | Free rooms, Room schedule |

The REST API, AI summary and persistence features get added to their owner's row once they are assigned.

## Run it

Everyone uses Flutter 3.50 stable or newer (`flutter upgrade`), because the project imports Material from `package:material_ui`.

```
flutter pub get
flutter run
```

Check before every PR:

```
flutter analyze
flutter test
```

## Project structure

| Folder | What's in it |
|---|---|
| `lib/` | App code: entry point, routes, and the folders below ([lib/README.md](lib/README.md)) |
| `lib/models/` | Data classes |
| `lib/providers/` | Riverpod state shared between screens |
| `lib/screens/` | One file per screen |
| `lib/theme/` | Colors and the app theme |
| `test/` | Unit and widget tests |
| `Midterm_BlueBerry/` | Proposal, slides and the Figma export |

Every folder has its own README.md with one line per file.

## How we work

- One branch per screen: `feature/<your-screen>`, PR into `main`. Mardon merges.
- Pull `main` before you start each day.
- Edit only the files you own. The owner is written at the top of each file.
- Navigate with the names in `AppRoutes` (`lib/app.dart`).
- Take colors from `lib/theme/app_theme.dart`, not hardcoded values.
- Keep logic in providers, not in widgets. Screens only display state and call providers.
- When you add or change a file, update the README.md of its folder.
- Commit small pieces several times a week from your own GitHub account. Weekly activity is graded, and code that arrives in one or two commits near the deadline gets 0 for Git activity.
