# backend/

The BlueBerry REST API: a small Dart server that serves the campus data to every phone and stores the updates professors post. It uses only `dart:io`, so it needs no extra packages.

## Files

- `server.dart`: `main` starts an `HttpServer` on port 8080 (or `PORT`), and `serve` answers each request on its own, so a slow phone doesn't hold up the others. `CampusApi` holds the routes and the posted updates; `handle(method, path, body)` returns an `ApiResponse` with a status code and a JSON body.

## Endpoints

| Method | Path | Returns |
|---|---|---|
| GET | `/courses` | every course |
| GET | `/rooms` | every classroom with its building and seats |
| GET | `/timetable` | every weekly class |
| GET | `/updates` | every update, newest first |
| POST | `/updates` | saves the update in the body and returns it with `201`. A bad body or an unknown course gets `400`. |

Unknown paths get `404`. A body that is not UTF-8 text gets `400`, and any other failed request gets `500`; the server keeps running either way. Every response allows requests from a browser (CORS), so the web build works too.

## Run it

From the project root:

```sh
dart run backend/server.dart
```

Then start the app with the server's address:

- Android emulator: `flutter run --dart-define=API_URL=http://10.0.2.2:8080`
- iOS simulator, Chrome or desktop: `flutter run --dart-define=API_URL=http://localhost:8080`
- Real phone on the same Wi-Fi: `flutter run --dart-define=API_URL=http://<computer's IP>:8080`

Without `API_URL`, the app uses the same sample data from memory and works offline.

## Flow

The server starts with `SampleData` built around the current time, so there are always classes today. Posted updates are kept in memory and are lost when the server stops.

## Dependencies

Uses `lib/data/sample_data.dart` and `lib/models/`. Called by `lib/services/api_client.dart` and tested by `test/backend_test.dart`.
