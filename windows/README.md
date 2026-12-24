# windows/

The Windows desktop project that `flutter create --platforms=windows` generated. Flutter builds the app code from `lib/` into it; we rarely edit anything here.

## Files we changed

None. Windows apps are not sandboxed and may use plain `http`, so the REST API and the AI summary need no extra settings.

## Run

`flutter run -d windows` on Windows with Visual Studio (not VS Code) and its "Desktop development with C++" workload. The computer running the API is `http://localhost:8080`. `flutter build windows` puts the app in `build/windows/x64/runner/Release/`: copy the whole folder, because `blueberry.exe` needs the DLLs and the `data/` folder next to it.

## Dependencies

Uses the code in `lib/`. Used by `flutter run -d windows` and `flutter build windows`.
