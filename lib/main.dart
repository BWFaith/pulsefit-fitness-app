import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: DevicePreview(
          enabled: !kReleaseMode, // off in release builds
          builder: (context) => const PulseFitApp(),
        )),
  );
}
