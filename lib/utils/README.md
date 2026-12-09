# lib/utils/

Small pure functions that several screens or providers share. Nothing here holds state or builds widgets, so every function is easy to unit test.

## Files

- `formatters.dart`: turns dates, times and durations into the text the Figma frames use, such as `formatTimeRange(600, 680)` → `10:00–11:20`, `formatDuration(140)` → `2 h 20 min` and `formatPostedAt` → `06:17`, `Yesterday` or `Oct 8`. Also `daysBetween`, which counts calendar days between two times.
- `validators.dart`: the Login form validators. `validateNewuuEmail` accepts only `@newuu.uz` addresses and `validatePassword` needs at least 6 characters. Each returns an error message, or null when the value is fine.

## Flow

Screens call these functions when they build text. Providers use `daysBetween` and `minuteOfDay` when they sort and filter.

## Dependencies

Uses no other app folder. Used by `lib/screens/`, `lib/widgets/`, `lib/providers/` and `test/`.
