import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../utils/json_utils.dart';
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
    final data = body is Map ? body['data'] : null;
    if (statusCode == 200 && body['success'] == true && data is Map) return asJson(data);
    throw error(fallback);
  }

  /// The server's own message when it is meant for the person using the app, otherwise [fallback].
  /// A 404 or 5xx without the envelope comes from the host or a crash, and explains nothing to them.
  ApiException error(String fallback) {
    final message = body is Map ? asString(body['message']) : '';
    final refused = statusCode >= 400 && statusCode < 500 && statusCode != 404;
    final useful = message.isNotEmpty && (body['success'] == false || (refused && body['success'] != true));
    return ApiException(useful ? message : '$fallback. Try again in a moment.', statusCode);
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
  static const Duration _timeout = Duration(seconds: 20);

  /// Shared by requests that find the token expired at the same moment. The server replaces the
  /// refresh token on use, so a second refresh with the old one would sign the user out.
  Future<bool>? _refreshing;

  Future<ApiResponse> get(String path, {Map<String, String>? query, bool auth = true}) => _send('GET', path, query: query, auth: auth);

  Future<ApiResponse> post(String path, {Map<String, String>? query, Object? body, bool auth = true}) =>
      _send('POST', path, query: query, body: body, auth: auth);

  Future<ApiResponse> _send(String method, String path, {Map<String, String>? query, Object? body, bool auth = true, bool isRetry = false}) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);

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

    final request = method == 'GET'
        ? _http.get(uri, headers: headers)
        : _http.post(uri, headers: headers, body: body == null ? null : jsonEncode(body));
    final res = await request.timeout(_timeout);

    // Centralized session handling — only for authenticated requests, so a 401
    // on the (unauthenticated) login screen never reports "Session expired".
    if (auth && (res.statusCode == 401 || res.statusCode == 403)) {
      // Attempt a one-shot token refresh before giving up. The retried request
      // re-reads the (now refreshed) access token at the top of _send.
      if (!isRetry && await (_refreshing ??= _tryRefresh().whenComplete(() => _refreshing = null))) {
        return _send(method, path, query: query, body: body, auth: auth, isRetry: true);
      }
      await AuthService.clearTokens();
      throw const SessionExpiredException();
    }

    return ApiResponse(res.statusCode, _decode(res));
  }

  /// Null for an empty body, and for one that is not JSON (a gateway's HTML error page).
  static dynamic _decode(http.Response res) {
    if (res.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(res.bodyBytes, allowMalformed: true));
    } on FormatException {
      return null;
    }
  }

  /// Exchanges the stored refresh token for a new pair (`POST /auth/refresh`).
  ///
  /// False means the server turned the token down, so the session is over. A connection problem is
  /// thrown instead: being offline must not sign anyone out.
  Future<bool> _tryRefresh() async {
    final refreshToken = await AuthService.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    final res = await _http
        .post(Uri.parse('$_base/auth/refresh'), headers: const {'Content-Type': 'application/json'}, body: jsonEncode({'refreshToken': refreshToken}))
        .timeout(_timeout);
    if (res.statusCode >= 500) throw const ApiException('QuickServe is not responding. Try again in a moment.');

    final body = _decode(res);
    if (res.statusCode != 200 || body is! Map || body['success'] != true) return false;
    final data = asJson(body['data']);
    final access = asString(data['accessToken']);
    if (access.isEmpty) return false;
    await AuthService.saveTokens(accessToken: access, refreshToken: asString(data['refreshToken'], refreshToken));
    return true;
  }
}
