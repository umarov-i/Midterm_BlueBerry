import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/utils/post_update_validators.dart';

import 'helpers.dart';

// Owner: Elshod.

void main() {
  group('Post update validators', () {
    test('room must look like UCA205', () {
      expect(validateRoom('UCA205'), isNull);
      expect(validateRoom('MATH104'), isNull);
      expect(validateRoom(' uca205 '), isNull);
      expect(validateRoom(''), 'Enter the new room');
      expect(validateRoom('B-204'), 'Use the format UCA205');
      expect(validateRoom('Room 5'), 'Use the format UCA205');
    });

    test('date can be today or later, not in the past', () {
      expect(validateDate(testNow, testNow), isNull);
      expect(validateDate(DateTime(2026, 12, 20), testNow), isNull);
      expect(validateDate(DateTime(2026, 12, 13), testNow), isNotNull);
      expect(validateDate(null, testNow), 'Pick a date');
    });

    test('message is required and at most 200 characters', () {
      expect(validateMessage('Same time.'), isNull);
      expect(validateMessage('   '), 'Write a short message');
      expect(validateMessage('a' * 201), 'At most 200 characters');
    });

    test('course and deadline title are required', () {
      expect(validateCourse(null), 'Pick a course');
      expect(validateCourse('SE202'), isNull);
      expect(validateDeadlineTitle(''), isNotNull);
      expect(validateDeadlineTitle('Lab 3 submission'), isNull);
    });
  });
}