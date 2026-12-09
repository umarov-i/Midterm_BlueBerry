# lib/data/

Where campus data comes from: the courses, rooms, timetable and updates the app shows.

## Files

- `sample_data.dart`: `SampleData`, the sample users, courses, rooms, timetable and updates that match the Figma frames. Dates are built around the current time, so the demo always has classes today and upcoming deadlines. The REST API server in `backend/` serves this data, and tests use it.
- `campus_repository.dart`: `CampusRepository`, the interface with one method per kind of data (`fetchCourses`, `fetchRooms`, `fetchTimetable`, `fetchUpdates`, `postUpdate`), and `SampleCampusRepository`, which serves `SampleData` from memory.

## Flow

Providers in `lib/providers/` call a `CampusRepository` and hand the results to screens. Because screens only see providers, switching from sample data to the REST API changes one provider, not the screens.

## Dependencies

Uses `lib/models/`. Used by `lib/providers/`, `backend/` and `test/`.
