import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_data.dart';
import '../models/app_user.dart';
import 'storage_provider.dart';

// Owner: Mardon.

/// The signed-in user, or null before sign-in.
/// Read it in build with `ref.watch(authProvider)`. The user is saved on the
/// phone, so the app opens signed in after a restart.
final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => ref.watch(storageProvider).loadUser();

  /// Signs in the sample user with this email and role. Any other
  /// @newuu.uz email also works in the demo: it gets the sample courses of
  /// its role.
  Future<void> signIn({required String email, required UserRole role}) async {
    final user = findSampleUser(email, role) ?? _newUser(email, role);
    state = user;
    await ref.read(storageProvider).saveUser(user);
  }

  /// Forgets the user, here and on the phone.
  Future<void> signOut() async {
    state = null;
    await ref.read(storageProvider).clearUser();
  }

  AppUser _newUser(String email, UserRole role) {
    final sample = role == UserRole.professor
        ? SampleData.professor
        : SampleData.student;
    return AppUser(
      id: email,
      name: nameFromEmail(email),
      email: email,
      role: role,
      courseIds: sample.courseIds,
    );
  }
}

/// The sample user with this [email] and [role], or null.
AppUser? findSampleUser(String email, UserRole role) {
  for (final user in SampleData.users) {
    if (user.email == email && user.role == role) return user;
  }
  return null;
}

/// 'e.xushvaqtov@newuu.uz' -> 'E Xushvaqtov'
String nameFromEmail(String email) {
  return email
      .split('@')
      .first
      .split(RegExp(r'[._-]'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}
