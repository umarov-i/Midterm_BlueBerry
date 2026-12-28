import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/providers/course_detail_provider.dart';

import 'helpers.dart';

// Owner: Istamjon.

void main() {
  test(
    'courseDetailProvider has the course, its classes and updates',
    () async {
      final container = makeContainer();

      final detail = await container.read(courseDetailProvider('SE202').future);

      expect(detail.course?.title, 'Mobile Programming');
      expect(detail.scheduleText, 'Tue, Thu · 08:30–10:30');
      expect(detail.roomText, 'Usually MATH305, Building MATH');
      expect(detail.updates.map((u) => u.id), ['u1', 'u7', 'u4', 'u9', 'u10']);
      expect(detail.deadlines.map((d) => d.headline), [
        'Lab 3 submission',
        'Midterm project demo',
      ]);
    },
  );

  test('an unknown course has no details', () async {
    final container = makeContainer();

    final detail = await container.read(courseDetailProvider('NOPE').future);

    expect(detail.course, isNull);
    expect(detail.scheduleText, isNull);
    expect(detail.updates, isEmpty);
  });
}