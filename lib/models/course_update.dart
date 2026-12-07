// Owner: Asadxon.

/// The four kinds of update a professor can post.
enum UpdateType {
  roomChange('Room change'),
  cancellation('Cancelled'),
  deadline('Deadline'),
  note('Note');

  const UpdateType(this.label);

  /// Text for the tag on update cards.
  final String label;
}

/// One update a professor posted to one course.
///
/// Fields that only some types use are nullable:
/// - room change: [affectedDate] and [newRoom]
/// - cancellation: [affectedDate]
/// - deadline: [deadlineTitle] and [dueAt]
class CourseUpdate {
  const CourseUpdate({
    required this.id,
    required this.courseId,
    required this.type,
    required this.message,
    required this.postedAt,
    this.affectedDate,
    this.dueAt,
    this.newRoom,
    this.deadlineTitle,
    this.seenCount = 0,
  });

  factory CourseUpdate.fromJson(Map<String, dynamic> json) {
    return CourseUpdate(
      id: json['id'] as String,
      courseId: json['courseId'] as String,
      type: UpdateType.values.byName(json['type'] as String),
      message: json['message'] as String,
      postedAt: DateTime.parse(json['postedAt'] as String),
      affectedDate: _parseDate(json['affectedDate']),
      dueAt: _parseDate(json['dueAt']),
      newRoom: json['newRoom'] as String?,
      deadlineTitle: json['deadlineTitle'] as String?,
      seenCount: json['seenCount'] as int? ?? 0,
    );
  }

  final String id;
  final String courseId;
  final UpdateType type;
  final String message;
  final DateTime postedAt;

  /// The day a room change or cancellation applies to.
  final DateTime? affectedDate;

  /// When a deadline is due.
  final DateTime? dueAt;

  /// The room a class moves to, e.g. 'B-204'.
  final String? newRoom;

  /// What is due, e.g. 'Lab 3 submission'.
  final String? deadlineTitle;

  /// How many students opened the update.
  final int seenCount;

  /// Bold first line of an update card, e.g. 'Moved to B-204'.
  String get headline {
    return switch (type) {
      UpdateType.roomChange => 'Moved to $newRoom',
      UpdateType.cancellation => 'Class cancelled',
      UpdateType.deadline => deadlineTitle ?? 'Deadline',
      UpdateType.note => _firstSentence(message),
    };
  }

  /// The message without the part already shown in [headline].
  /// A note's first sentence is its headline, so it is left out here.
  String get details {
    if (type != UpdateType.note) return message;
    return message.substring(_firstSentence(message).length).trim();
  }

  /// Whether this update changes a class on [day] (same calendar date).
  bool affectsDay(DateTime day) {
    final date = affectedDate;
    return date != null &&
        date.year == day.year &&
        date.month == day.month &&
        date.day == day.day;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'type': type.name,
      'message': message,
      'postedAt': postedAt.toIso8601String(),
      'affectedDate': affectedDate?.toIso8601String(),
      'dueAt': dueAt?.toIso8601String(),
      'newRoom': newRoom,
      'deadlineTitle': deadlineTitle,
      'seenCount': seenCount,
    };
  }

  static DateTime? _parseDate(Object? value) {
    return value == null ? null : DateTime.parse(value as String);
  }

  /// 'Bring laptops. The lab is hands-on.' -> 'Bring laptops.'
  static String _firstSentence(String text) {
    final end = text.indexOf('. ');
    return end == -1 ? text : text.substring(0, end + 1);
  }
}
