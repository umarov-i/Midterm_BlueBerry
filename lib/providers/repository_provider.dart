import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/campus_repository.dart';

// Owner: Mardon.

/// The source of campus data. Every data provider reads from here, so tests
/// and the REST API swap the source in this one place.
final campusRepositoryProvider = Provider<CampusRepository>(
  (ref) => SampleCampusRepository(DateTime.now()),
);
