import 'package:flutter/foundation.dart';

/// Environment-aware REST API configuration for `center_point_backend`.
///
/// Override at build/run time with:
/// `flutter run --dart-define=API_BASE_URL=https://api.centerpoint.ng`
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const Duration timeout = Duration(seconds: 25);

  /// Primary backend origin.
  ///
  /// Uses `http://127.0.0.1:4000` by default on Android so physical USB devices
  /// work out of the box over `adb reverse tcp:4000 tcp:4000`, with automatic
  /// fallback to `http://10.0.2.2:4000` for Android emulators in [fallbackBaseUrls].
  static String get baseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return _stripTrailingSlash(_envBaseUrl.trim());
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://127.0.0.1:4000';
    }
    return 'http://localhost:4000';
  }

  /// Automatic local-dev fallback origins tried only when [API_BASE_URL] is not
  /// explicitly provided and the primary local loopback fails to connect.
  static List<String> get fallbackBaseUrls {
    if (_envBaseUrl.trim().isNotEmpty) {
      return const [];
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return const ['http://10.0.2.2:4000'];
    }
    return const [];
  }

  static String _stripTrailingSlash(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
