# lib/utils/

Small pure functions that several screens or providers share. Nothing here holds state or builds widgets, so every function is easy to unit test.

## Files

- `formatters.dart`: turns dates, times and durations into the text the Figma frames use, such as `formatTimeRange(600, 680)` → `10:00–11:20`, `formatDuration(140)` → `2 h 20 min` and `formatPostedAt` → `06:17`, `Yesterday` or `Oct 8`. Also `daysBetween`, which counts calendar days between two times.
- `validators.dart`: the Login form validators. `validateNewuuEmail` accepts only `@newuu.uz` addresses and `validatePassword` needs at least 6 characters.
- `post_update_validators.dart`: the Post update form validators: a course is picked, the room looks like `UCA205` (building letters, then three digits), the date is not in the past, a deadline has a title, and the message has 1 to 200 characters.

Every validator returns an error message, or null when the value is fine, which is what `TextFormField.validator` expects.

## Flow

Screens call these functions when they build text and validate forms. Providers use `daysBetween` and `minuteOfDay` when they sort and filter.

## Dependencies

Uses no other app folder. Used by `lib/screens/`, `lib/widgets/`, `lib/providers/`, `lib/services/` and `test/`.