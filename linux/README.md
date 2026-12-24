# linux/

The Linux desktop project that `flutter create --platforms=linux` generated. Flutter builds the app code from `lib/` into it; we rarely edit anything here.

## Files we changed

None. Linux apps are not sandboxed and may use plain `http`, so the REST API and the AI summary need no extra settings.

## Run

`flutter run -d linux` on Linux with `clang`, `cmake`, `ninja-build`, `pkg-config` and `libgtk-3-dev` installed (`flutter doctor` lists what is missing). The computer running the API is `http://localhost:8080`. `flutter build linux` puts the app in `build/linux/x64/release/bundle/`: copy the whole folder, because the `blueberry` program needs the `lib/` and `data/` folders next to it.

## Dependencies

Uses the code in `lib/`. Used by `flutter run -d linux` and `flutter build linux`.
