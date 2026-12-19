import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/api_campus_repository.dart';
import '../data/campus_repository.dart';
import '../services/api_client.dart';

// Owner: Mardon.

/// The REST API address, set when running the app:
/// `flutter run --dart-define=API_URL=http://10.0.2.2:8080`.
/// Without it the app uses the built-in sample data and works offline.
const apiUrl = String.fromEnvironment('API_URL');

/// The source of campus data. Every data provider reads from here, so tests
/// and the REST API swap the source in this one place.
final campusRepositoryProvider = Provider<CampusRepository>((ref) {
  if (apiUrl.isEmpty) return SampleCampusRepository(DateTime.now());

  final client = http.Client();
  ref.onDispose(client.close);
  return ApiCampusRepository(
    ApiClient(baseUrl: Uri.parse(apiUrl), client: client),
  );
});
