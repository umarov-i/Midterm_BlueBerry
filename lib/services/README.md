# lib/services/

Code that talks to the outside world over the network.

## Files

- `api_client.dart`: `ApiClient`, which calls the REST API in `backend/` with the `http` package (`fetchCourses`, `fetchRooms`, `fetchTimetable`, `fetchUpdates`, `postUpdate`) and parses the JSON with the models' `fromJson`. An error status, invalid JSON or no answer within 10 seconds throws `ApiException`.

## Flow

`campusRepositoryProvider` creates an `ApiClient` when the app is started with `--dart-define=API_URL=...` and wraps it in `ApiCampusRepository` (`lib/data/`). The providers call the repository, the repository calls the client, and screens show loading, an error with Retry, or the data.

## Dependencies

Uses `lib/models/` and the `http` package. Used by `lib/data/` and `lib/providers/`. Tested in `test/api_client_test.dart` with `MockClient`.
