# lib/providers/

Riverpod state shared by more than one screen. Logic such as signing in, filtering and sorting goes here, so screens only display state.

## Files

- `auth_provider.dart`: `authProvider`, a `NotifierProvider` holding the signed-in `AppUser`, or `null` before sign-in. `signIn(email, role)` builds the user and their course list; `signOut()` clears it.

## Flow

Screens read state in `build` with `ref.watch(...)` and rebuild when it changes. In callbacks they change it with `ref.read(...notifier).method()`. For example, Login calls `signIn`, and the Today feed watches `authProvider` to decide whether to show the professor's + button.

## Dependencies

Uses `lib/models/`. Used by `lib/screens/` and `test/`.
