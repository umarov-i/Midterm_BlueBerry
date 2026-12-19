# android/

The Android project that `flutter create` generated. Flutter builds the app code from `lib/` into it; we rarely edit anything here.

## Files we changed

- `app/build.gradle.kts`: the app ID `uz.newuu.blueberry`. Release builds are signed with the debug key, which is enough for the demo.
- `app/src/main/AndroidManifest.xml`: asks for the `INTERNET` permission, which the REST API and the AI summary need in release builds, and sets `usesCleartextTraffic`, because the demo API in `backend/` runs on plain `http`.

## Run

`flutter run` with an Android emulator or phone connected. From the emulator, the computer running the API is `http://10.0.2.2:8080`.

## Dependencies

Uses the code in `lib/`. Used by `flutter run` and `flutter build apk`.
