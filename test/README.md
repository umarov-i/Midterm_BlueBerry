# test/

Automated tests, run with `flutter test` (135 tests). Unit tests check logic without the UI. Widget tests pump a screen or the whole app and act like a user. Every test runs at a fixed time, Monday 14 December 2026 at 10:40, on the sample data, so results never depend on the day.

## Files

Shared setup:

- `helpers.dart`: not a test file. `testNow`, `testOverrides` (sample data, fixed clock, storage in memory), `makeContainer` for unit tests, `pumpApp` and `pumpScreen` for widget tests, `signInThroughForm`, `FlakyRepository` (fails until told not to, for error states) and `MemoryStorage`.

Models, data and shared logic:

- `models_test.dart`: when a timetable slot is busy, update headlines, `affectsDay`, and JSON round trips of every model
- `sample_data_test.dart`: the sample data is consistent, built around now, and newest first
- `formatters_test.dart`: times, durations, dates, "posted" labels and `daysBetween`
- `shared_providers_test.dart`: `updatesProvider`, `add()`, `coursesByIdProvider` and today's schedule with changes applied
- `shared_widgets_test.dart`: the type tag colors and the loading, error with Retry, empty and data states of `AsyncValueView`
- `theme_test.dart`: the light and dark themes: their colors, readable text in both (contrast of at least 4.5 to 1), widgets taking colors from the current theme, and every tab in the light theme
- `theme_mode_test.dart`: the theme button: the app follows the phone until a theme is picked, picking one on Login or Today switches the app and the status bar, and the pick stays after a restart
- `auth_test.dart`: the Login validators, signing in as a sample user or a new user, and signing out
- `widget_test.dart`: the whole app: an invalid Login form, a student's tabs, the professor's + button, and route arguments

One pair per screen (provider unit tests, then widget tests):

- `today_provider_test.dart`, `today_feed_test.dart`: today's classes and changes, this week's updates, expanding a card, opening a course, error and Retry, the professor's "Seen by", and a returned post going to the top
- `course_detail_provider_test.dart`, `course_detail_screen_test.dart`: one course's details, both tabs, a new post appearing, empty tabs, error and Retry
- `deadlines_provider_test.dart`, `deadlines_screen_test.dart`: order, course filter, week groups, urgency, the chips, error and Retry
- `post_update_validators_test.dart`, `post_update_test.dart`: each validator, then the form: errors when empty, and the update it returns for a room change and a deadline
- `free_rooms_provider_test.dart`, `free_rooms_screen_test.dart`: free time per room, the 1 h+ and 2 h+ filters, the grid, opening a room, error and Retry
- `room_schedule_provider_test.dart`, `room_schedule_screen_test.dart`: free gaps and their notes, free or in use now, the timeline, the current-time line, the empty state, error and Retry

REST API, AI and saved data:

- `backend_test.dart`: the server's routes, called without opening a port, and the server on a local port with a broken and a slow client
- `api_client_test.dart`: the API client against `MockClient`: URLs, parsing, the POST body, error statuses and invalid JSON
- `ai_service_test.dart`: the AI prompt, the request body, reading the reply (text blocks only, refusals, empty answers) and the HTTP call with `MockClient`
- `ai_summary_test.dart`: which updates get summarized, and the card's summary and error with Retry
- `storage_service_test.dart`: saving the user, read updates and the theme with `SharedPreferences.setMockInitialValues`
- `session_test.dart`: the user survives a restart, a saved user skips Login, and sign-in saves the user
- `seen_updates_test.dart`: read updates survive a restart, Sign out returns to Login, and opening an update removes its New mark

## Flow

Unit tests build a `ProviderContainer` with `makeContainer` and read providers. Widget tests wrap a screen, or `BlueBerryApp`, in a provider scope with the same overrides, tap and type like a user, then check what is on screen. No test uses the network: the API and the AI are answered by `MockClient`.

## Dependencies

Uses `lib/` and `backend/server.dart`.