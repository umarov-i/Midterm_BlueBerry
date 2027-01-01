# lib/providers/

Riverpod state shared between screens. Logic such as signing in, filtering, sorting and time math goes here, so screens only display state.

## Files

Shared by several screens:

- `auth_provider.dart`: `authProvider`, the signed-in `AppUser`, or `null`. `signIn(email, role)` builds the user and saves it on the phone; `signOut()` forgets it. On launch it loads the saved user.
- `storage_provider.dart`: `storageProvider`, where data is saved on the phone. `main()` fills it with `PrefsStorageService`; tests use memory instead.
- `repository_provider.dart`: `campusRepositoryProvider`, the data source: the REST API when `API_URL` is set, otherwise the sample data.
- `clock_provider.dart`: `clockProvider`, the current time. Providers use it instead of `DateTime.now()`, so tests can fix the time.
- `courses_provider.dart`: `coursesProvider` (every course) and `coursesByIdProvider` (courses by id, for showing a code's title).
- `timetable_provider.dart`: `timetableProvider` (every weekly class) and `roomsProvider` (every classroom).
- `updates_provider.dart`: `updatesProvider`, every update, newest first. `add(update)` saves a new post and puts it on top, so the Today feed, Course detail and Deadlines all show it at once.
- `schedule_provider.dart`: `todayScheduleProvider`, today's classes with today's room changes and cancellations applied, and the pure function `scheduleForDay` behind it.
- `theme_mode_provider.dart`: `themeModeProvider`, the theme picked with the theme button: light, dark, or the same as the phone. `pick(mode)` switches the app at once and saves it on the phone.

One per screen:

- `today_provider.dart`: `todayFeedProvider` for the Today feed: the user's classes today, this week's updates to their courses, and how many classes changed.
- `course_detail_provider.dart`: `courseDetailProvider(courseId)`: one course's details, weekly times, updates and upcoming deadlines.
- `deadlines_provider.dart`: `deadlinesProvider(courseId)`: upcoming deadlines, soonest first, for one course or all of them. Also `groupByWeek` (This week, Next week, Later) and the urgency colors and "1 day left" labels.
- `free_rooms_provider.dart`: `freeRoomsProvider(minMinutes)`: rooms free right now for at least that long, the longest free first.
- `room_schedule_provider.dart`: `roomScheduleProvider(room)`: one room's classes today, the free gaps between them, and whether it is free now.
- `ai_summary_provider.dart`: `aiSummaryProvider`, the AI summary of today's updates. It only calls the AI when the user taps "Summarize today".
- `seen_updates_provider.dart`: `seenUpdatesProvider`, the updates the user has opened, saved on the phone. The Today feed marks the others as New.

## Flow

Screens read state in `build` with `ref.watch(...)` and rebuild when it changes. In callbacks they change it with `ref.read(...notifier).method()`. Providers that load data return an `AsyncValue`, so screens can show loading, an error with Retry, or the data. Retry calls `ref.invalidate` on the providers that load from the repository.

Providers that take an argument (`courseDetailProvider('CS301')`) are Riverpod families: one cached state per argument.

## Dependencies

Uses `lib/data/`, `lib/services/`, `lib/models/` and `lib/utils/`. Used by `lib/screens/`, `lib/widgets/`, `lib/app.dart` and `test/`.