import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../../services/auth_service.dart';
import 'api_exception.dart';

/// Decoded result of an HTTP call: the status code plus the JSON body
/// (a `Map`, `List`, or `null`). The client intentionally does NOT auto-unwrap
/// the `{success, data}` envelope — endpoints differ (`/payments/options` has
/// no envelope, `/orders/place` returns the whole body), so each service reads
/// what it needs. Standard-envelope endpoints use [unwrapData].
class ApiResponse {
  final int statusCode;
  final dynamic body;

  const ApiResponse(this.statusCode, this.body);

  /// For standard-envelope endpoints (`{success, message, data}`). Returns
  /// `body['data']` on success, otherwise throws [ApiException] with the
  /// server message (or [fallback]).
  Map<String, dynamic> unwrapData({String fallback = 'Request failed'}) {
    if (statusCode == 200 && body is Map && body['success'] == true) {
      return body['data'] as Map<String, dynamic>;
    }
    final msg = (body is Map ? body['message'] as String? : null) ?? fallback;
    throw ApiException(msg, statusCode);
  }
}

/// Single HTTP entry point for the app.
///
/// Owns transport, the base URL, the bearer-token header, and — for
/// authenticated requests — centralized session handling: a missing token or a
/// 401/403 clears the token store and throws [SessionExpiredException]. This
/// replaces the per-service inline `401` checks and `AuthService.throwIfUnauthorized`.
///
/// Use via [ApiClient.instance]. The instance is swappable and the constructor
/// accepts an [http.Client], so tests can inject a `MockClient`.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  /// Default app-wide instance. Non-final so tests can replace it.
  static ApiClient instance = ApiClient();

  static const String _base = ApiConstants.baseUrl;

  Future<ApiResponse> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) =>
      _send('GET', path, query: query, auth: auth);

  Future<ApiResponse> post(
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
  }) =>
      _send('POST', path, query: query, body: body, auth: auth);

  Future<ApiResponse> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    bool isRetry = false,
  }) async {
    final uri = Uri.parse('$_base$path').replace(
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );

    final headers = <String, String>{'Content-Type': 'application/json'};

    if (auth) {
      final token = await AuthService.getAccessToken();
      // A missing token is itself an expired session — fixes the old bug where
      // a null token threw a generic message that never routed to login.
      if (token == null || token.isEmpty) {
        await AuthService.clearTokens();
        throw const SessionExpiredException();
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final res = method == 'GET'
        ? await _http.get(uri, headers: headers)
        : await _http.post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );

    // Centralized session handling — only for authenticated requests, so a 401
    // on the (unauthenticated) login screen never reports "Session expired".
    if (auth && (res.statusCode == 401 || res.statusCode == 403)) {
      // Attempt a one-shot token refresh before giving up. The retried request
      // re-reads the (now refreshed) access token at the top of _send.
      if (!isRetry && await _tryRefresh()) {
        return _send(method, path,
            query: query, body: body, auth: auth, isRetry: true);
      }
      await AuthService.clearTokens();
      throw const SessionExpiredException();
    }

    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    return ApiResponse(res.statusCode, decoded);
  }

  /// Exchanges the stored refresh token for a fresh access token.
  ///
  /// Returns `true` and persists the new tokens on success; `false` on any
  /// failure (no refresh token, non-200, bad shape, network error) so the
  /// caller falls back to [SessionExpiredException] — i.e. if the backend has
  /// no `/auth/refresh` endpoint yet, behaviour is exactly as before.
  ///
  /// Assumed contract (swap if the real endpoint differs):
  ///   POST /auth/refresh { "refreshToken": "..." }
  ///   -> 200 { "success": true, "data": { "accessToken", "refreshToken" } }
  Future<bool> _tryRefresh() async {
    final refreshToken = await AuthService.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final res = await _http.post(
        Uri.parse('$_base/auth/refresh'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );
      if (res.statusCode != 200 || res.body.isEmpty) return false;
      final body = jsonDecode(res.body);
      if (body is! Map || body['success'] != true) return false;
      final data = body['data'];
      if (data is! Map) return false;
      final newAccess = data['accessToken'];
      if (newAccess is! String || newAccess.isEmpty) return false;
      final newRefresh = data['refreshToken'];
      await AuthService.saveTokens(
        accessToken: newAccess,
        refreshToken:
            (newRefresh is String && newRefresh.isNotEmpty) ? newRefresh : refreshToken,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
