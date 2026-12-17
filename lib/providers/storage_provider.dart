import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

// Owner: Asadxon.

/// Where the app saves data on the phone. Opening shared_preferences takes a
/// moment, so main() opens it before the app starts and overrides this
/// provider with the result. Tests override it with an in-memory version.
final storageProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError('main() overrides storageProvider'),
);
