# lib/data/

Where campus data comes from: the courses, rooms, timetable and updates the app shows.

## Files

- `campus_repository.dart`: `CampusRepository`, the interface with one method per kind of data (`fetchCourses`, `fetchRooms`, `fetchTimetable`, `fetchUpdates`, `postUpdate`), and `SampleCampusRepository`, which serves `SampleData` from memory.
- `api_campus_repository.dart`: `ApiCampusRepository`, the same interface backed by the REST API through `ApiClient` (`lib/services/`).
- `sample_data.dart`: `SampleData`, the sample users, courses, rooms, timetable and updates that match the Figma frames. Dates are built around the current time, so the demo always has classes today and upcoming deadlines. The server in `backend/` serves this data, and tests use it.

## Flow

`campusRepositoryProvider` picks the source: the REST API when the app is started with `--dart-define=API_URL=...`, otherwise the sample data. Providers in `lib/providers/` call the repository and hand the results to screens. Because screens only see providers, switching the source changes one provider, not the screens.

## Dependencies

Uses `lib/models/` and `lib/services/`. Used by `lib/providers/`, `backend/` and `test/`.