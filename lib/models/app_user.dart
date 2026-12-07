// Owner: Asadxon.

enum UserRole { student, professor }

/// A signed-in student or professor.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.courseIds,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.values.byName(json['role'] as String),
      courseIds: List<String>.from(json['courseIds'] as List),
    );
  }

  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// Courses the student takes, or the professor teaches.
  final List<String> courseIds;

  bool get isProfessor => role == UserRole.professor;

  /// 'Elshod Xushvaqtov' -> 'EX', shown in the avatar on the Today feed.
  String get initials {
    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'courseIds': courseIds,
    };
  }
}
