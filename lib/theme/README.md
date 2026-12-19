# lib/theme/

The app's look, in one place, so screens never hardcode colors or sizes.

## Files

- `app_theme.dart`: `AppColors`, the colors picked from the Figma frames (background, surfaces, text, primary, a text/background pair for each update type, and green and amber for free rooms), and `AppTheme.dark`, the `ThemeData` with the text sizes and the styles of app bars, cards, inputs, buttons, chips, tabs, expandable cards, snack bars and the navigation bar.

## Logic

`AppTheme.dark` is passed to `MaterialApp`, so widgets get the styling automatically. A screen that needs a specific color takes it from `Theme.of(context)` or `AppColors`, and text sizes from `Theme.of(context).textTheme`.

## Dependencies

Uses no other app folder. Used by `lib/app.dart`, `lib/screens/`, `lib/widgets/` and `test/`.