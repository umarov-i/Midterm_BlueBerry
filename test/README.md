# test/

Automated tests, run with `flutter test`. Unit tests check logic without the UI. Widget tests pump the app and act like a user.

## Files

- `widget_test.dart`:
  - **Unit tests:** the login email and password validators
  - **Widget tests:**
    - an invalid form shows errors and stays on Login
    - a student signs in and sees 3 tabs and no + button
    - a professor's + button opens Post update
    - the course and room routes pass their argument to the screen

## Flow

Widget tests wrap `BlueBerryApp` in a `ProviderScope`, sign in through the real Login form, then navigate and check what is on screen.

## Dependencies

Uses `lib/app.dart`, `lib/screens/` and, through them, `lib/providers/` and `lib/models/`.
