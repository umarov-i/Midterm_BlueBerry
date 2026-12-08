// Owner: Asadxon.

/// A course taught at NewUU, e.g. CS301 Mobile Programming.
class Course {
  const Course({
    required this.id,
    required this.code,
    required this.title,
    required this.professorName,
    required this.studentCount,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String,
      professorName: json['professorName'] as String,
      studentCount: json['studentCount'] as int,
    );
  }

  final String id;

  /// Shown in the UI, e.g. 'CS301'.
  final String code;
  final String title;
  final String professorName;

  /// Used for "Seen by 41 of 46 students" and "Post to 46 students".
  final int studentCount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'professorName': professorName,
      'studentCount': studentCount,
    };
  }
}
