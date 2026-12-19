import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';

import '../backend/server.dart';
import 'helpers.dart';

// Owner: Mardon. The server's routes, called without opening a port.

void main() {
  late CampusApi api;

  setUp(() => api = CampusApi(SampleData(testNow)));

  test('GET routes return the sample data as JSON lists', () {
    expect(api.handle('GET', '/courses', '').body, hasLength(10));
    expect(api.handle('GET', '/rooms', '').body, hasLength(6));
    expect(api.handle('GET', '/timetable', '').status, 200);
    expect(api.handle('GET', '/updates', '').body, hasLength(11));
  });

  test('POST /updates stores the update at the top', () {
    final update = CourseUpdate(
      id: 'new',
      courseId: 'CS301',
      type: UpdateType.note,
      message: 'Bring laptops.',
      postedAt: testNow,
    );

    final response = api.handle(
      'POST',
      '/updates',
      jsonEncode(update.toJson()),
    );
    final updates = api.handle('GET', '/updates', '').body as List;

    expect(response.status, 201);
    expect((updates.first as Map)['id'], 'new');
  });

  test('a bad body or an unknown course is rejected with 400', () {
    final unknown = CourseUpdate(
      id: 'x',
      courseId: 'NOPE',
      type: UpdateType.note,
      message: 'Hi.',
      postedAt: testNow,
    );

    expect(api.handle('POST', '/updates', 'not json').status, 400);
    expect(
      api.handle('POST', '/updates', jsonEncode(unknown.toJson())).status,
      400,
    );
  });

  test('unknown paths return 404', () {
    expect(api.handle('GET', '/nothing', '').status, 404);
    expect(api.handle('DELETE', '/updates', '').status, 404);
  });
}
