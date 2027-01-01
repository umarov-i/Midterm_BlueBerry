# lib/theme/

The app's look, in one place, so screens never hardcode colors or sizes.

## Files

- `app_theme.dart`: `AppColors`, a theme extension with two sets of colors: `AppColors.dark`, picked from the Figma frames, and `AppColors.light`, with darker blue, red, amber and green so text stays readable on white. Each set has the same names (background, surfaces, text, primary, a text/background pair for each update type, and green and amber for free rooms). `AppTheme.light` and `AppTheme.dark` are the `ThemeData` of each set, built by one function, with the text sizes and the styles of app bars, cards, inputs, buttons, chips, tabs, expandable cards, snack bars and the navigation bar.

## Logic

`AppTheme.dark` is passed to `MaterialApp`, so widgets get the styling automatically. A screen that needs a specific color takes it from `context.colors`, which gives the set of the current theme, or from `Theme.of(context)`, and text sizes from `Theme.of(context).textTheme`.

## Dependencies

Uses no other app folder. Used by `lib/app.dart`, `lib/screens/`, `lib/widgets/` and `test/`.