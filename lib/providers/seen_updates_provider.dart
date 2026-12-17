import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';
import 'storage_provider.dart';

// Owner: Asadxon.

/// Ids of the updates the signed-in user has opened. The Today feed marks
/// the others as New. Saved on the phone, so they stay read after a restart.
final seenUpdatesProvider = NotifierProvider<SeenUpdatesNotifier, Set<String>>(
  SeenUpdatesNotifier.new,
);

class SeenUpdatesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final user = ref.watch(authProvider);
    if (user == null) return const {};
    return ref.read(storageProvider).loadSeenUpdates(user.id);
  }

  /// Marks the update with [updateId] as read and saves it.
  Future<void> markSeen(String updateId) async {
    final user = ref.read(authProvider);
    if (user == null || state.contains(updateId)) return;
    state = {...state, updateId};
    await ref.read(storageProvider).saveSeenUpdates(user.id, state);
  }
}
