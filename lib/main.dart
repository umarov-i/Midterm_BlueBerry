import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/storage_provider.dart';
import 'services/storage_service.dart';

// Owner: Mardon. Saved data added by Asadxon.

Future<void> main() async {
  // Plugins such as shared_preferences need Flutter set up first.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    // retry: null turns off Riverpod's automatic retries. Screens show the
    // error with a Retry button instead, so the user decides when to retry.
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        storageProvider.overrideWithValue(PrefsStorageService(prefs)),
      ],
      child: const BlueBerryApp(),
    ),
  );
}
