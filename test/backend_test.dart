import 'dart:convert';
import 'dart:io';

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
    expect(api.handle('GET', '/courses', '').body, hasLength(140));
    expect(api.handle('GET', '/rooms', '').body, hasLength(27));
    expect(api.handle('GET', '/timetable', '').status, 200);
    expect(api.handle('GET', '/updates', '').body, hasLength(11));
  });

  test('POST /updates stores the update at the top', () {
    final update = CourseUpdate(
      id: 'new',
      courseId: 'SE202',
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

  group('the HTTP server', () {
    late HttpServer server;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      serve(server, api);
    });

    tearDown(() => server.close(force: true));

    test(
      'a body that is not UTF-8 gets 400 and the server keeps going',
      () async {
        final bad = await _request(server.port, 'POST', '/updates', [
          0xff,
          0xfe,
        ]);
        final next = await _request(server.port, 'GET', '/courses', []);

        expect(bad, startsWith('HTTP/1.1 400'));
        expect(next, startsWith('HTTP/1.1 200'));
      },
    );

    test('a phone that sends slowly or hangs up blocks no one', () async {
      // Promises a 100-byte body but sends only part of it.
      final slow = await Socket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
      );
      slow.write(
        'POST /updates HTTP/1.1\r\nHost: localhost\r\n'
        'Content-Length: 100\r\n\r\n{"id":',
      );
      await slow.flush();

      final whileWaiting = await _request(
        server.port,
        'GET',
        '/rooms',
        [],
      ).timeout(const Duration(seconds: 5));
      slow.destroy();
      final afterHangUp = await _request(server.port, 'GET', '/rooms', []);

      expect(whileWaiting, startsWith('HTTP/1.1 200'));
      expect(afterHangUp, startsWith('HTTP/1.1 200'));
    });
  });
}

/// Sends [body] as raw bytes, as a broken client might, and returns the
/// response as text.
Future<String> _request(
  int port,
  String method,
  String path,
  List<int> body,
) async {
  final socket = await Socket.connect(InternetAddress.loopbackIPv4, port);
  socket.add(
    utf8.encode(
      '$method $path HTTP/1.1\r\nHost: localhost\r\n'
      'Content-Length: ${body.length}\r\nConnection: close\r\n\r\n',
    ),
  );
  socket.add(body);
  await socket.flush();
  final response = await utf8.decoder.bind(socket).join();
  socket.destroy();
  return response;
}
