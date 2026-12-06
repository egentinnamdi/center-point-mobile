import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../error/exceptions.dart';
import 'api_config.dart';
import 'api_endpoints.dart';
import 'auth_token_store.dart';

/// Controls which Bearer token [CpApiClient] attaches to an outbound request.
enum ApiAuthMode {
  none,
  optionalSession,
  onboarding,
  session,
  onboardingOrSession,
}

/// Shared REST + multipart HTTP client talking to `center_point_backend`.
///
/// Handles `{ ok, data, error }` envelope parsing, Bearer token injection,
/// automatic Android physical-device (`127.0.0.1`) -> emulator (`10.0.2.2`) fallback,
/// one-shot access token refresh on `401`, and typed [AppException] mapping.
final class CpApiClient {
  CpApiClient({
    String? baseUrl,
    List<String>? fallbackBaseUrls,
    http.Client? httpClient,
    required this.tokenStore,
    this.timeout = ApiConfig.timeout,
  })  : _activeBaseUrl =
            (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/$'), ''),
        _fallbackBaseUrls = baseUrl != null
            ? (fallbackBaseUrls ?? const [])
            : (fallbackBaseUrls ?? ApiConfig.fallbackBaseUrls),
        _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  String _activeBaseUrl;
  String get baseUrl => _activeBaseUrl;
  bool _originPinned = false;
  Future<bool>? _inFlightRefresh;

  final List<String> _fallbackBaseUrls;
  final AuthTokenStore tokenStore;
  final Duration timeout;
  final http.Client _client;
  final bool _ownsClient;

  Uri _uriFor(String origin, String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$origin$normalizedPath');
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    ApiAuthMode authMode = ApiAuthMode.session,
  }) {
    return _executeWithRefresh(
      authMode: authMode,
      send: (origin, headers) =>
          _client.get(_uriFor(origin, path), headers: headers),
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    ApiAuthMode authMode = ApiAuthMode.none,
  }) {
    return _executeWithRefresh(
      authMode: authMode,
      send: (origin, headers) => _client.post(
        _uriFor(origin, path),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String fileField,
    required List<int> fileBytes,
    required String filename,
    required String mimeType,
    Map<String, String>? fields,
    ApiAuthMode authMode = ApiAuthMode.onboardingOrSession,
  }) {
    return _executeWithRefresh(
      authMode: authMode,
      requestTimeout: const Duration(seconds: 45),
      send: (origin, headers) async {
        final request = http.MultipartRequest('POST', _uriFor(origin, path));
        request.headers.addAll(headers);
        if (fields != null && fields.isNotEmpty) {
          request.fields.addAll(fields);
        }
        request.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            fileBytes,
            filename: filename,
            contentType: MediaType.parse(mimeType),
          ),
        );
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
    );
  }

  Future<http.Response> _sendWithOriginFallback(
    Map<String, String> headers,
    Future<http.Response> Function(String origin, Map<String, String> headers)
        send, {
    Duration? requestTimeout,
  }) async {
    final effectiveTimeout = requestTimeout ?? timeout;
    final candidates = <String>[
      _activeBaseUrl,
      if (!_originPinned)
        for (final fb in _fallbackBaseUrls)
          if (fb != _activeBaseUrl) fb.replaceAll(RegExp(r'/$'), ''),
    ];

    Object? lastError;
    for (int i = 0; i < candidates.length; i++) {
      final origin = candidates[i];
      // Primary origin gets the full timeout (connection refused on 127.0.0.1 fails in <20ms).
      // Fallback emulator origin (10.0.2.2) uses a short 4s probe so physical devices never hang 25s.
      final attemptTimeout =
          i == 0 ? effectiveTimeout : const Duration(seconds: 4);
      try {
        final res = await send(origin, headers).timeout(attemptTimeout);
        _originPinned = true;
        if (origin != _activeBaseUrl) {
          _activeBaseUrl = origin;
          debugPrint('[CpApiClient] Switched active backend origin to $origin');
        }
        return res;
      } catch (err) {
        lastError = err;
        debugPrint('[CpApiClient] Connection error on $origin: $err');
        // Never blindly retry a timed-out primary request against an emulator fallback.
        if (i == 0 && err is TimeoutException) {
          break;
        }
      }
    }

    if (lastError is TimeoutException && candidates.length == 1) {
      throw const NetworkException(
        'Request timed out. Make sure the backend is running on port 4000.',
      );
    }
    throw NetworkException(
      'Could not reach Center Point server ($_activeBaseUrl). Ensure backend is running and run: adb reverse tcp:4000 tcp:4000',
    );
  }

  Future<Map<String, dynamic>> _executeWithRefresh({
    required ApiAuthMode authMode,
    required Future<http.Response> Function(
      String origin,
      Map<String, String> headers,
    ) send,
    Duration? requestTimeout,
    bool isRetry = false,
  }) async {
    final headers = await _buildHeaders(authMode);
    final response = await _sendWithOriginFallback(
      headers,
      send,
      requestTimeout: requestTimeout,
    );

    if (response.statusCode == 401 &&
        !isRetry &&
        (authMode == ApiAuthMode.session ||
            authMode == ApiAuthMode.optionalSession ||
            authMode == ApiAuthMode.onboardingOrSession)) {
      final refreshed = await _tryRefreshSession();
      if (refreshed) {
        return _executeWithRefresh(
          authMode: authMode,
          send: send,
          requestTimeout: requestTimeout,
          isRetry: true,
        );
      }
    }

    return _decodeResponse(response);
  }

  Future<Map<String, String>> _buildHeaders(ApiAuthMode authMode) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    String? token;
    switch (authMode) {
      case ApiAuthMode.none:
        token = null;
      case ApiAuthMode.optionalSession:
      case ApiAuthMode.session:
        token = await tokenStore.getAccessToken();
      case ApiAuthMode.onboarding:
        token = await tokenStore.getOnboardingToken() ??
            await tokenStore.getAccessToken();
      case ApiAuthMode.onboardingOrSession:
        token = await tokenStore.getAccessToken() ??
            await tokenStore.getOnboardingToken();
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Public single-flight session refresh backed by `POST /v1/auth/token/refresh`.
  /// Deduplicates concurrent callers so refresh-token rotation never triggers replay revocation.
  Future<bool> refreshSession() {
    final existing = _inFlightRefresh;
    if (existing != null) return existing;

    final future = _performRefreshSession().whenComplete(() {
      _inFlightRefresh = null;
    });
    _inFlightRefresh = future;
    return future;
  }

  Future<bool> _tryRefreshSession() => refreshSession();

  Future<bool> _performRefreshSession() async {
    final refreshToken = await tokenStore.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final res = await _client
          .post(
            _uriFor(_activeBaseUrl, ApiEndpoints.refreshToken),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(timeout);

      if (res.statusCode == 401 || res.statusCode == 403) {
        await tokenStore.clearAll();
        return false;
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return false;
      }

      final payload = _decodeJsonBody(res.body);
      final data = payload['data'];
      if (data is Map<String, dynamic>) {
        final nextAccess = data['accessToken'] as String?;
        final nextRefresh = data['refreshToken'] as String?;
        if (nextAccess != null &&
            nextAccess.isNotEmpty &&
            nextRefresh != null &&
            nextRefresh.isNotEmpty) {
          await tokenStore.clearOnboardingToken();
          await tokenStore.saveSessionTokens(
            accessToken: nextAccess,
            refreshToken: nextRefresh,
          );
          return true;
        }
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = _decodeJsonBody(response.body);
    final isOkFlag = body['ok'];
    final status = response.statusCode;

    if (status >= 200 && status < 300 && isOkFlag != false) {
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return body;
    }

    final errorObj = body['error'];
    String message = 'Something went wrong. Please try again.';
    String? code;

    if (errorObj is Map<String, dynamic>) {
      if (errorObj['message'] is String &&
          (errorObj['message'] as String).trim().isNotEmpty) {
        message = (errorObj['message'] as String).trim();
      }
      if (errorObj['code'] is String) {
        code = errorObj['code'] as String;
      }
      final details = errorObj['details'];
      if (details is Map<String, dynamic>) {
        final fieldErrors = details['fieldErrors'];
        if (fieldErrors is Map<String, dynamic>) {
          for (final entry in fieldErrors.entries) {
            final value = entry.value;
            if (value is List && value.isNotEmpty && value.first is String) {
              message = value.first as String;
              break;
            }
          }
        }
      }
    } else if (body['message'] is String) {
      message = body['message'] as String;
    }

    if (status == 401) {
      throw UnauthorizedException(message, statusCode: status, code: code);
    }
    if (status == 400 || status == 422) {
      throw ValidationException(message, statusCode: status, code: code);
    }
    throw ServerException(message, statusCode: status, code: code);
  }

  Map<String, dynamic> _decodeJsonBody(String rawBody) {
    if (rawBody.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{'data': decoded};
    } catch (_) {
      return const <String, dynamic>{};
    }
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
