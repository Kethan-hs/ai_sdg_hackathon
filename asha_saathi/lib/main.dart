// lib/main.dart

import 'package.flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'modules/voice/services/whisper_service.dart'; // Import the mock service

// A global instance for the mock service to ensure it's a singleton.
// In a real app, this would be managed by a service locator or dependency injection framework like Riverpod.
final mockWhisperService = WhisperService();

void main() async {
  // Ensure that Flutter bindings are initialized before calling native code.
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientation to portrait mode, as this is a mobile-first app.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize any critical, app-wide services before the app starts.
  // Here, we pre-load our mock Whisper model so it's ready when needed.
  await mockWhisperService.initialize();

  runApp(const AshaSaathiApp());
}