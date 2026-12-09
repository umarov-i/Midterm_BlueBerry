import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

// Owner: Mardon.

void main() {
  runApp(
    // retry: null turns off Riverpod's automatic retries. Screens show the
    // error with a Retry button instead, so the user decides when to retry.
    ProviderScope(retry: (_, _) => null, child: const BlueBerryApp()),
  );
}
