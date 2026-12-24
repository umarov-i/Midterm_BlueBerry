import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:blueberry/data/api_campus_repository.dart';
import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';
import 'package:blueberry/services/api_client.dart';

import 'helpers.dart';

// Owner: Mardon. The HTTP calls are answered by MockClient, so no server runs.

ApiClient clientFor(MockClientHandler handler) {
  return ApiClient(
    baseUrl: Uri.parse('http://api.test:8080'),
    client: MockClient(handler),
  );
}

http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  test('fetchCourses calls GET /courses and parses the courses', () async {
    late Uri called;
    final api = clientFor((request) async {
      called = request.url;
      return jsonResponse(SampleData.courses.map((c) => c.toJson()).toList());
    });

    final courses = await api.fetchCourses();

    expect(called.toString(), 'http://api.test:8080/courses');
    expect(courses.length, SampleData.courses.length);
    expect(courses.first.title, 'Mobile Programming');
  });

  test('fetchUpdates keeps dates and the newest-first order', () async {
    final updates = SampleData(testNow).updates;
    final api = clientFor(
      (_) async => jsonResponse(updates.map((u) => u.toJson()).toList()),
    );

    final result = await api.fetchUpdates();

    expect(result.map((u) => u.id), updates.map((u) => u.id));
    expect(result.first.affectedDate, updates.first.affectedDate);
  });

  test('postUpdate sends the update as JSON and reads it back', () async {
    final update = CourseUpdate(
      id: 'new',
      courseId: 'CS301',
      type: UpdateType.roomChange,
      message: 'Same time.',
      postedAt: testNow,
      affectedDate: testNow,
      newRoom: 'B-204',
    );
    late http.Request sent;
    final api = clientFor((request) async {
      sent = request;
      return jsonResponse(jsonDecode(request.body), 201);
    });

    final saved = await api.postUpdate(update);

    expect(sent.method, 'POST');
    expect(sent.url.path, '/updates');
    expect(sent.headers['content-type'], startsWith('application/json'));
    expect(saved.newRoom, 'B-204');
    expect(saved.type, UpdateType.roomChange);
  });

  test('an error status throws ApiException', () async {
    final api = clientFor((_) async => jsonResponse({'error': 'down'}, 500));

    expect(api.fetchTimetable(), throwsA(isA<ApiException>()));
  });

  test('invalid JSON throws ApiException', () async {
    final api = clientFor((_) async => http.Response('<html>', 200));

    expect(api.fetchRooms(), throwsA(isA<ApiException>()));
  });

  test('ApiCampusRepository loads rooms through the client', () async {
    final repository = ApiCampusRepository(
      clientFor(
        (_) async =>
            jsonResponse(SampleData.rooms.map((r) => r.toJson()).toList()),
      ),
    );

    final rooms = await repository.fetchRooms();

    expect(rooms.map((r) => r.name), contains('UCA204'));
  });
}
