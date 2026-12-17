import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';
import '../models/course_update.dart';
import '../models/room.dart';
import '../models/timetable_slot.dart';

// Owner: Mardon. Talks to the REST API in backend/.

/// Thrown when the server answers with an error status or invalid JSON.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

/// Calls the BlueBerry REST API and turns its JSON into models.
///
/// Endpoints: GET /courses, GET /rooms, GET /timetable, GET /updates and
/// POST /updates.
class ApiClient {
  ApiClient({required this.baseUrl, required this.client});

  /// e.g. http://10.0.2.2:8080 from the Android emulator.
  final Uri baseUrl;

  /// Sends the requests. Tests pass a MockClient here.
  final http.Client client;

  /// Waits this long for an answer before giving up.
  static const timeout = Duration(seconds: 10);

  Future<List<Course>> fetchCourses() async {
    final list = await _getList('courses');
    return list.map((json) => Course.fromJson(json)).toList();
  }

  Future<List<Room>> fetchRooms() async {
    final list = await _getList('rooms');
    return list.map((json) => Room.fromJson(json)).toList();
  }

  Future<List<TimetableSlot>> fetchTimetable() async {
    final list = await _getList('timetable');
    return list.map((json) => TimetableSlot.fromJson(json)).toList();
  }

  /// Newest first, as the server sends them.
  Future<List<CourseUpdate>> fetchUpdates() async {
    final list = await _getList('updates');
    return list.map((json) => CourseUpdate.fromJson(json)).toList();
  }

  /// Sends [update] and returns it as the server stored it.
  Future<CourseUpdate> postUpdate(CourseUpdate update) async {
    final response = await client
        .post(
          _url('updates'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode(update.toJson()),
        )
        .timeout(timeout);
    final json = _decode(response);
    if (json is! Map<String, dynamic>) {
      throw const ApiException('Expected an object from POST /updates');
    }
    return CourseUpdate.fromJson(json);
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final response = await client.get(_url(path)).timeout(timeout);
    final json = _decode(response);
    if (json is! List) throw ApiException('Expected a list from GET /$path');
    return json.cast<Map<String, dynamic>>();
  }

  /// Adds [path] to [baseUrl], with or without a slash at its end.
  Uri _url(String path) {
    final base = baseUrl.path.endsWith('/') ? baseUrl.path : '${baseUrl.path}/';
    return baseUrl.replace(path: '$base$path');
  }

  Object? _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        '${response.request?.method} ${response.request?.url.path} '
        'failed with ${response.statusCode}',
      );
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('The server sent invalid JSON');
    }
  }
}
