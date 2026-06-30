// lib/config/app_config.dart
import 'dart:io';

class AppConfig {
  AppConfig._();

  // Base URL
  // - Android EMULATOR: http://10.0.2.2:8000
  // - Physical phone (USB or same WiFi): http://<your-pc-local-ip>:8000
  // - iOS simulator: http://localhost:8000
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.180.140.133:8000'; // your PC's local WiFi IP
    }
    return 'http://localhost:8000';
  }

  static const String appName = 'BurnoutGuard';
  static const String tagline = 'Track. Predict. Thrive.';
  static const String version = '1.0.0';

  // Stress level thresholds (score 0–100)
  static const double lowThreshold = 33.0;
  static const double moderateThreshold = 66.0;

  // Timeouts
  static const int connectTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  // Pagination
  static const int pageSize = 10;

  // Stress level strings
  static const String levelLow = 'Low';
  static const String levelModerate = 'Moderate';
  static const String levelHigh = 'High';
}