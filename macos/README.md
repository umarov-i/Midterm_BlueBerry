# macos/

The macOS desktop project that `flutter create --platforms=macos` generated. Flutter builds the app code from `lib/` into it; we rarely edit anything here.

## Files we changed

- `Runner/DebugProfile.entitlements`, `Runner/Release.entitlements`: `com.apple.security.network.client`, so the sandboxed app may send requests to the REST API and the AI summary.
- `Runner/Info.plist`: `NSAppTransportSecurity` → `NSAllowsLocalNetworking`, so the app may call the demo API in `backend/` over plain `http` on the local network.

## Run

`flutter run -d macos` on a Mac with Xcode. The computer running the API is `http://localhost:8080`. `flutter build macos` puts the app in `build/macos/Build/Products/Release/blueberry.app`.

## Dependencies

Uses the code in `lib/`. Used by `flutter run -d macos` and `flutter build macos`.
