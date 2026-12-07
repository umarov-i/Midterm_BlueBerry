# lib/screens/

One file per screen. Each screen builds its UI, reads shared state from `lib/providers/`, and navigates with `AppRoutes`. The owner of each file is written at the top of it.

## Files

- `login_screen.dart`: screen 1. A form with a role picker (Student or Professor), a `@newuu.uz` email and a password of at least 6 characters. On sign-in it replaces itself with the home shell.
- `home_shell.dart`: the bottom navigation bar with the Today, Deadlines and Rooms tabs. An `IndexedStack` keeps each tab's scroll position.
- `today_feed_screen.dart`: screen 2. Today's classes and new updates for the user's courses. Professors get a + button that opens Post update.
- `course_detail_screen.dart`: screen 3. One course's updates and deadlines in two tabs. Opened with the course id as the argument.
- `deadlines_screen.dart`: screen 4. Every upcoming deadline, soonest first, with a course filter.
- `post_update_screen.dart`: screen 5. The professor's form for posting an update to one course. Returns the new update with `Navigator.pop`.
- `free_rooms_screen.dart`: screen 6. Classrooms that are free right now, and for how long.
- `room_schedule_screen.dart`: screen 7. One room's day. Opened with the room name as the argument.

## Flow

Login → home shell (Today, Deadlines, Rooms) → Course detail, Room schedule or Post update on top.

## Dependencies

Uses `lib/providers/`, `lib/models/`, `lib/theme/` and `AppRoutes` from `lib/app.dart`. Used by `lib/app.dart` (routes) and `test/`.
