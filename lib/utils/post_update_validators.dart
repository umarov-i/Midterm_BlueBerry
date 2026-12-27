// Owner: Elshod. Checks for the Post update form. Each returns an error
// message, or null when the value is fine, as TextFormField expects.

/// The most characters a message can have.
const maxMessageLength = 200;

/// A room name: the building in capital letters, then three digits,
/// e.g. 'UCA205'.
final _roomPattern = RegExp(r'^[A-Z]+\d{3}$');

String? validateCourse(String? courseId) {
  if (courseId == null || courseId.isEmpty) return 'Pick a course';
  return null;
}

String? validateRoom(String? value) {
  final room = value?.trim().toUpperCase() ?? '';
  if (room.isEmpty) return 'Enter the new room';
  if (!_roomPattern.hasMatch(room)) return 'Use the format UCA205';
  return null;
}

/// [date] must be [today] or later. Only the calendar day counts.
String? validateDate(DateTime? date, DateTime today) {
  if (date == null) return 'Pick a date';
  final day = DateTime(date.year, date.month, date.day);
  final first = DateTime(today.year, today.month, today.day);
  if (day.isBefore(first)) return "The date can't be in the past";
  return null;
}

String? validateDeadlineTitle(String? value) {
  final title = value?.trim() ?? '';
  if (title.isEmpty) return 'Enter what is due, e.g. Lab 3 submission';
  if (title.length > 60) return 'At most 60 characters';
  return null;
}

String? validateMessage(String? value) {
  final message = value?.trim() ?? '';
  if (message.isEmpty) return 'Write a short message';
  if (message.length > maxMessageLength) {
    return 'At most $maxMessageLength characters';
  }
  return null;
}