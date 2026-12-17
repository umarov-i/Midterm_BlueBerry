import 'dart:convert';
import 'dart:io';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/models/course_update.dart';

// Owner: Mardon. The BlueBerry REST API.
//
// Run from the project root:   dart run backend/server.dart
// Then start the app with:      flutter run --dart-define=API_URL=http://10.0.2.2:8080
// (10.0.2.2 is the computer as seen from the Android emulator. On a real
// phone, use the computer's Wi-Fi IP address instead.)

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final api = CampusApi(SampleData(DateTime.now()));
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('BlueBerry API on http://localhost:$port');

  await for (final request in server) {
    final body = await utf8.decoder.bind(request).join();
    final response = api.handle(request.method, request.uri.path, body);
    stdout.writeln(
      '${request.method} ${request.uri.path} -> ${response.status}',
    );

    request.response
      ..statusCode = response.status
      ..headers.contentType = ContentType.json
      // Lets the app call the API when it runs in a browser too.
      ..headers.set('access-control-allow-origin', '*')
      ..headers.set('access-control-allow-headers', 'content-type')
      ..headers.set('access-control-allow-methods', 'GET, POST, OPTIONS');
    if (response.body != null) {
      request.response.write(jsonEncode(response.body));
    }
    await request.response.close();
  }
}

/// A status code and a JSON body.
class ApiResponse {
  const ApiResponse(this.status, this.body);

  final int status;
  final Object? body;
}

/// The API's routes. Kept apart from the HTTP server, so tests can call
/// [handle] without opening a port.
class CampusApi {
  CampusApi(this._data) {
    _updates.addAll(_data.updates);
  }

  final SampleData _data;

  /// Updates posted while the server runs. They are lost on restart.
  final List<CourseUpdate> _updates = [];

  ApiResponse handle(String method, String path, String body) {
    return switch ((method, path)) {
      ('OPTIONS', _) => const ApiResponse(204, null),
      ('GET', '/courses') => _list(SampleData.courses.map((c) => c.toJson())),
      ('GET', '/rooms') => _list(SampleData.rooms.map((r) => r.toJson())),
      ('GET', '/timetable') => _list(_data.timetable.map((s) => s.toJson())),
      ('GET', '/updates') => _list(_updates.map((u) => u.toJson())),
      ('POST', '/updates') => _postUpdate(body),
      _ => const ApiResponse(404, {'error': 'Not found'}),
    };
  }

  ApiResponse _list(Iterable<Map<String, dynamic>> items) {
    return ApiResponse(200, items.toList());
  }

  ApiResponse _postUpdate(String body) {
    final CourseUpdate update;
    try {
      update = CourseUpdate.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {
      return const ApiResponse(400, {'error': 'Invalid update'});
    }
    final known = SampleData.courses.any((c) => c.id == update.courseId);
    if (!known) return const ApiResponse(400, {'error': 'Unknown course'});

    // Newest first, like GET /updates returns them.
    _updates.insert(0, update);
    return ApiResponse(201, update.toJson());
  }
}
