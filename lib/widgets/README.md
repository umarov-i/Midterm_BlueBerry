# lib/widgets/

Widgets that more than one screen uses, so every screen looks and behaves the same.

## Files

- `async_value_view.dart`: `AsyncValueView`, which shows data that loads from the network in one of four states: a spinner while loading, an error with a Retry button, an empty message, or the data itself. It also has `ErrorState` and `EmptyState` for screens that need those states on their own.
- `update_type_tag.dart`: `UpdateTypeTag`, the colored CANCELLED / ROOM CHANGE / DEADLINE / NOTE tag, and `updateTypeColors`, which gives the text and background color for each type.
- `section_label.dart`: `SectionLabel`, the small uppercase heading above a group of cards, such as "TODAY'S CLASSES".

## Flow

Screens pass a provider's `AsyncValue` to `AsyncValueView`, together with what to do on Retry (usually `ref.invalidate(provider)`) and how to build the data.

## Dependencies

Uses `lib/models/` and `lib/theme/`. Used by `lib/screens/` and `test/`.