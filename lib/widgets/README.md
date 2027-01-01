# lib/widgets/

Widgets that more than one screen uses, so every screen looks and behaves the same.

## Files

- `async_value_view.dart`: `AsyncValueView`, which shows data that loads from the network in one of four states: a spinner while loading, an error with a Retry button, an empty message, or the data itself. It also has `ErrorState` and `EmptyState` for screens that need those states on their own.
- `update_type_tag.dart`: `UpdateTypeTag`, the colored CANCELLED / ROOM CHANGE / DEADLINE / NOTE tag, and `updateTypeColors`, which gives the text and background color for each type from the set of colors it is given.
- `section_label.dart`: `SectionLabel`, the small uppercase heading above a group of cards, such as "TODAY'S CLASSES".
- `update_card.dart`: `UpdateCard`, an update as an expandable card: tag, time posted, course and headline, and the details when opened. Options show who read it (for professors), hide the course code (on Course detail) and add a New mark.
- `deadline_card.dart`: `DeadlineCard`, a deadline with its date, title, course and a "1 day left" pill that turns red or amber as the deadline gets close. Used by Deadlines and Course detail.
- `ai_summary_card.dart`: `AiSummaryCard`, the "Summarize today" button, then the AI summary, a spinner, "Nothing changed today", or an error with Retry.
- `theme_mode_button.dart`: `ThemeModeButton`, the button on Login and the Today feed that opens a Light / Dark / System default menu. Its icon shows the current pick.

## Flow

Screens pass a provider's `AsyncValue` to `AsyncValueView`, together with what to do on Retry (usually `ref.invalidate(provider)`) and how to build the data. Cards take plain models and callbacks, so the screen decides what a tap does. Widgets take their colors from `context.colors`, so they follow the light or dark theme.

## Dependencies

Uses `lib/models/`, `lib/providers/` (the AI card and the deadline urgency), `lib/services/`, `lib/utils/` and `lib/theme/`. Used by `lib/screens/` and `test/`.