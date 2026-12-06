import 'package:shared_preferences/shared_preferences.dart';

/// Persists short-lived onboarding JWTs and authenticated session tokens.
abstract interface class AuthTokenStore {
  Future<String?> getOnboardingToken();
  Future<void> saveOnboardingToken(String token);
  Future<void> clearOnboardingToken();

  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveSessionTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<void> clearAll();
}

/// Fast in-memory token store for tests and isolated environments.
final class InMemoryAuthTokenStore implements AuthTokenStore {
  String? _onboardingToken;
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<String?> getOnboardingToken() async => _onboardingToken;

  @override
  Future<void> saveOnboardingToken(String token) async {
    _onboardingToken = token.isEmpty ? null : token;
  }

  @override
  Future<void> clearOnboardingToken() async {
    _onboardingToken = null;
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> saveSessionTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken.isEmpty ? null : accessToken;
    _refreshToken = refreshToken.isEmpty ? null : refreshToken;
  }

  @override
  Future<void> clearAll() async {
    _onboardingToken = null;
    _accessToken = null;
    _refreshToken = null;
  }
}

/// `SharedPreferences`-backed token store with an in-memory write-through cache.
final class SharedPrefsAuthTokenStore implements AuthTokenStore {
  static const String _kOnboardingToken = 'cp_auth_onboarding_token';
  static const String _kAccessToken = 'cp_auth_access_token';
  static const String _kRefreshToken = 'cp_auth_refresh_token';

  SharedPreferences? _prefs;
  String? _onboardingCache;
  String? _accessCache;
  String? _refreshCache;
  bool _hydrated = false;

  Future<SharedPreferences?> _ensurePrefs() async {
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
      if (!_hydrated) {
        _onboardingCache ??= _prefs!.getString(_kOnboardingToken);
        _accessCache ??= _prefs!.getString(_kAccessToken);
        _refreshCache ??= _prefs!.getString(_kRefreshToken);
        _hydrated = true;
      }
      return _prefs;
    } catch (_) {
      // Gracefully fall back to in-memory cache if plugin channel is unavailable.
      return null;
    }
  }

  @override
  Future<String?> getOnboardingToken() async {
    if (_onboardingCache != null) return _onboardingCache;
    await _ensurePrefs();
    return _onboardingCache;
  }

  @override
  Future<void> saveOnboardingToken(String token) async {
    final normalized = token.trim().isEmpty ? null : token.trim();
    _onboardingCache = normalized;
    final prefs = await _ensurePrefs();
    if (prefs == null) return;
    if (normalized == null) {
      await prefs.remove(_kOnboardingToken);
    } else {
      await prefs.setString(_kOnboardingToken, normalized);
    }
  }

  @override
  Future<void> clearOnboardingToken() async {
    _onboardingCache = null;
    final prefs = await _ensurePrefs();
    await prefs?.remove(_kOnboardingToken);
  }

  @override
  Future<String?> getAccessToken() async {
    if (_accessCache != null) return _accessCache;
    await _ensurePrefs();
    return _accessCache;
  }

  @override
  Future<String?> getRefreshToken() async {
    if (_refreshCache != null) return _refreshCache;
    await _ensurePrefs();
    return _refreshCache;
  }

  @override
  Future<void> saveSessionTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final normAccess = accessToken.trim().isEmpty ? null : accessToken.trim();
    final normRefresh =
        refreshToken.trim().isEmpty ? null : refreshToken.trim();
    _accessCache = normAccess;
    _refreshCache = normRefresh;
    final prefs = await _ensurePrefs();
    if (prefs == null) return;
    if (normAccess != null) {
      await prefs.setString(_kAccessToken, normAccess);
    }
    if (normRefresh != null) {
      await prefs.setString(_kRefreshToken, normRefresh);
    }
  }

  @override
  Future<void> clearAll() async {
    _onboardingCache = null;
    _accessCache = null;
    _refreshCache = null;
    final prefs = await _ensurePrefs();
    if (prefs == null) return;
    await prefs.remove(_kOnboardingToken);
    await prefs.remove(_kAccessToken);
    await prefs.remove(_kRefreshToken);
  }
}
