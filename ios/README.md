# ios/

The iOS project that `flutter create` generated. Flutter builds the app code from `lib/` into it; we rarely edit anything here.

## Files we changed

- `Runner/Info.plist`: `NSAppTransportSecurity` → `NSAllowsLocalNetworking`, so the app may call the demo API in `backend/` over plain `http` on the local network.

## Run

`flutter run` with an iOS simulator or iPhone connected (needs a Mac with Xcode). From the simulator, the computer running the API is `http://localhost:8080`.

## Dependencies

Uses the code in `lib/`. Used by `flutter run` and `flutter build ios`.
