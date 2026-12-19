# lib/screens/

One file per screen. Each screen builds its UI, reads state from `lib/providers/`, and navigates with `AppRoutes`. The owner of each file is written at the top of it, with the Figma frames it follows.

## Files

- `login_screen.dart`: screen 1. A form with a role picker (Student or Professor), a `@newuu.uz` email and a password of at least 6 characters. On sign-in it replaces itself with the home shell.
- `home_shell.dart`: the bottom navigation bar with the Today, Deadlines and Rooms tabs. An `IndexedStack` keeps each tab's scroll position and filters.
- `today_feed_screen.dart`: screen 2. The date, a banner with the number of changed classes, the "Summarize today" AI card, today's classes, and the week's updates as expandable cards with New marks. Professors see who read each post and get a + button that opens Post update. The Sign out button is next to the avatar.
- `course_detail_screen.dart`: screen 3. One course's code, title, professor and weekly times, then Updates and Deadlines tabs.
- `deadlines_screen.dart`: screen 4. Upcoming deadlines grouped by week, with filter chips for each course.
- `post_update_screen.dart`: screen 5. The professor's form: course, type, then fields for that type (new room, date, deadline title and time) and a message of up to 200 characters. Returns the new update with `Navigator.pop`.
- `free_rooms_screen.dart`: screen 6. A grid of rooms free right now, green for an hour or more and amber for less, with Any time, 1 h+ and 2 h+ chips.
- `room_schedule_screen.dart`: screen 7. One room's day as a timeline of classes and free gaps, with a blue line at the current time.

## Flow

Login → home shell (Today, Deadlines, Rooms) → Course detail, Room schedule or Post update on top. Every screen that loads data shows a spinner while loading, an error with a Retry button, and a message when there is nothing to show.

## Dependencies

Uses `lib/providers/`, `lib/widgets/`, `lib/models/`, `lib/utils/`, `lib/theme/` and `AppRoutes` from `lib/app.dart`. Used by `lib/app.dart` (routes) and `test/`.