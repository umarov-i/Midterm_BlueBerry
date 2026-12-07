# lib/theme/

The app's look, in one place, so screens never hardcode colors or sizes.

## Files

- `app_theme.dart`: `AppColors`, the colors picked from the Figma frames (background, surfaces, text, primary, and a text/background pair for each update type), and `AppTheme.dark`, the `ThemeData` for app bars, cards, inputs, buttons, the segmented button and the navigation bar.

## Logic

`AppTheme.dark` is passed to `MaterialApp`, so widgets get the styling automatically. A screen that needs a specific color takes it from `Theme.of(context)` or `AppColors`.

## Dependencies

Uses no other app folder. Used by `lib/app.dart` and `lib/screens/`.
