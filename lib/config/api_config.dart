import 'package:flutter/foundation.dart';

class ApiConfig {
  // Optional override for a physical phone:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
  static const String _overrideUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_overrideUrl.isNotEmpty) return _overrideUrl;
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000'; // Android emulator -> your computer
    }
    return 'http://localhost:3000';
  }

  // Searches make two YouTube calls on the server, so allow some time.
  static const Duration timeout = Duration(seconds: 20);
}