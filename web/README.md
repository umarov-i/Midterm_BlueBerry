# web/

Files for running the app in a browser with `flutter run -d chrome`. `flutter create` generated them; the app code is in `lib/`.

## Files

- `index.html`: the page that loads the compiled Flutter app
- `manifest.json`: the web app's name, colors and icons, used when it is installed as a web app
- `favicon.png`: the browser tab icon
- `icons/`: the app icons that `manifest.json` lists

## Dependencies

Used by `flutter build web` and `flutter run -d chrome`. Uses no app folder directly; it loads the app compiled from `lib/`.
