import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_data.dart';
import '../models/app_user.dart';

// Owner: Mardon.

/// The signed-in user, or null before sign-in.
/// Read it in build with `ref.watch(authProvider)`.
final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  /// Signs in the sample user with this email and role. Any other
  /// @newuu.uz email also works in the demo: it gets the sample courses of
  /// its role.
  void signIn({required String email, required UserRole role}) {
    state = findSampleUser(email, role) ?? _newUser(email, role);
  }

  void signOut() => state = null;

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
