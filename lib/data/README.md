# lib/data/

Where campus data comes from: the courses, rooms, timetable and updates the app shows.

## Files

- `campus_repository.dart`: `CampusRepository`, the interface with one method per kind of data (`fetchCourses`, `fetchRooms`, `fetchTimetable`, `fetchUpdates`, `postUpdate`), and `SampleCampusRepository`, which serves `SampleData` from memory.
- `api_campus_repository.dart`: `ApiCampusRepository`, the same interface backed by the REST API through `ApiClient` (`lib/services/`).
- `sample_data.dart`: `SampleData`, the users, courses, rooms, timetable and sample updates. The courses, rooms, students and professors are real; seat and student counts and the updates are made up. Update dates are built around the current time, so the demo always has fresh posts and upcoming deadlines. The server in `backend/` serves this data, and tests use it.
- `edupage_timetable.dart`: the real Fall 2026 timetable from newuu.edupage.org: every class in the 27 study rooms, all groups, and the classes of our group (JSE 2) in other rooms, such as the Conference Hall lectures. A session of one of our courses for another group gets its own id, such as `CS331 · JCS 1`, so it fills the room without showing up in our Today feed.

## Flow

`campusRepositoryProvider` picks the source: the REST API when the app is started with `--dart-define=API_URL=...`, otherwise the sample data. Providers in `lib/providers/` call the repository and hand the results to screens. Because screens only see providers, switching the source changes one provider, not the screens.

## Dependencies

Uses `lib/models/` and `lib/services/`. Used by `lib/providers/`, `backend/` and `test/`.