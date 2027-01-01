# lib/services/

Code that talks to the outside world: the REST API, the cloud AI model and the phone's storage. Providers call these classes; screens never do.

## Files

- `api_client.dart`: `ApiClient`, which calls the REST API in `backend/` with the `http` package (`fetchCourses`, `fetchRooms`, `fetchTimetable`, `fetchUpdates`, `postUpdate`) and parses the JSON with the models' `fromJson`. An error status, invalid JSON or no answer within 10 seconds throws `ApiException`.
- `ai_service.dart`: `AiService`, which sends the day's updates to the Claude API (model `claude-opus-5-5`, Anthropic's Messages API over HTTP) and returns a two or three sentence summary. `buildSummaryPrompt`, `buildRequestBody` and `readSummary` are separate functions, so they are unit tested without the network. The key comes from `--dart-define=AI_API_KEY=...` and is never in the code. Problems such as a wrong key, a busy service or a declined request throw `AiException` with a message for the user.
- `storage_service.dart`: `StorageService`, what the app saves on the phone (the signed-in user, the updates each user has opened, and the theme picked on the phone: light, dark or the same as the phone), and `PrefsStorageService`, which saves it with `shared_preferences`.

## Flow

- REST API: `campusRepositoryProvider` creates an `ApiClient` when `API_URL` is set and wraps it in `ApiCampusRepository` (`lib/data/`).
- AI: the "Summarize today" button calls `aiSummaryProvider`, which picks today's updates and calls `AiService.summarize`. The request asks for low effort, since a short summary needs little thinking, and turns on server-side fallbacks (`fallbacks: "default"`), so a declined request is retried on another model in the same call.
- Storage: `main()` opens `shared_preferences` and gives `PrefsStorageService` to `storageProvider`. `authProvider`, `seenUpdatesProvider` and `themeModeProvider` read and write through it.

## Dependencies

Uses `lib/models/`, `lib/utils/` and the `http` and `shared_preferences` packages. Used by `lib/data/`, `lib/providers/` and `lib/main.dart`. Tested with `MockClient` and mock preferences in `test/`.