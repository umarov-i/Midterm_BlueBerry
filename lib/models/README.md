# lib/models/

Plain Dart data classes for the things the app shows. No Flutter widgets and no state live here.

## Files

- `app_user.dart`: `AppUser` (id, name, email, role, course ids) and the `UserRole` enum (`student`, `professor`). `isProfessor` decides whether the Post update button is shown.

## Logic

Classes are immutable: every field is `final` and constructors are `const`. A field that only some records use is nullable.

## Dependencies

Uses no other app folder. Used by `lib/providers/`, `lib/screens/` and `test/`.
