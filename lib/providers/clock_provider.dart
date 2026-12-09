import 'package:flutter_riverpod/flutter_riverpod.dart';

// Owner: Mardon.

/// Returns the current time. Providers call `ref.watch(clockProvider)()`
/// instead of `DateTime.now()`, so tests can replace it with a fixed time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
