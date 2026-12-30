import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:quick_serve_flutter/core/network/api_client.dart';
import 'package:quick_serve_flutter/core/network/api_exception.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Default: a logged-in user with a token in (mocked) secure storage.
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok'});
  });

  ApiClient clientReturning(int status, String body) => ApiClient(httpClient: MockClient((_) async => http.Response(body, status)));

  group('unwrapData (standard envelope)', () {
    test('returns data on success', () async {
      final c = clientReturning(
        200,
        jsonEncode({
          'success': true,
          'data': {'x': 1},
        }),
      );
      final res = await c.get('/homepage');
      expect(res.unwrapData(), {'x': 1});
    });

    test('throws ApiException with server message on failure', () async {
      final c = clientReturning(200, jsonEncode({'success': false, 'message': 'nope'}));
      final res = await c.get('/menu');
      expect(() => res.unwrapData(), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'nope')));
    });

    test('falls back to provided message when none from server', () async {
      final c = clientReturning(500, jsonEncode({'success': false}));
      final res = await c.get('/homepage');
      expect(
        () => res.unwrapData(fallback: 'Failed to load homepage'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', startsWith('Failed to load homepage'))),
      );
    });

    test('does not repeat what the host says when the server is gone', () async {
      final c = clientReturning(404, jsonEncode({'status': 'error', 'code': 404, 'message': 'Application not found'}));
      final res = await c.get('/homepage');
      expect(res.error('Could not load services').message, 'Could not load services. Try again in a moment.');
    });
  });

  group('centralized session handling (auth requests)', () {
    test('401 -> SessionExpiredException', () async {
      final c = clientReturning(401, jsonEncode({'message': 'x'}));
      expect(() => c.get('/homepage'), throwsA(isA<SessionExpiredException>()));
    });

    test('403 -> SessionExpiredException', () async {
      final c = clientReturning(403, '');
      expect(() => c.get('/homepage'), throwsA(isA<SessionExpiredException>()));
    });

    test('null/empty token -> SessionExpiredException, no HTTP call', () async {
      FlutterSecureStorage.setMockInitialValues({}); // no token
      var called = false;
      final c = ApiClient(
        httpClient: MockClient((_) async {
          called = true;
          return http.Response('', 200);
        }),
      );
      await expectLater(c.get('/homepage'), throwsA(isA<SessionExpiredException>()));
      expect(called, isFalse, reason: 'must short-circuit before the request');
    });
  });

  group('auth:false (login endpoints) skips session mapping', () {
    test('401 on /auth/* does NOT become SessionExpiredException', () async {
      FlutterSecureStorage.setMockInitialValues({}); // even with no token
      final c = clientReturning(401, jsonEncode({'success': false, 'message': 'bad otp'}));
      final res = await c.post('/auth/verify-otp', auth: false, body: {'otp': '000000'});
      expect(res.statusCode, 401); // returned, not thrown
    });
  });

  group('per-endpoint semantics preserved', () {
    test('payment: no-envelope options parse', () async {
      final c = clientReturning(
        200,
        jsonEncode({
          'options': [
            {'code': 'cod', 'displayName': 'COD', 'enabled': true},
          ],
        }),
      );
      final res = await c.get('/payments/options');
      expect(res.statusCode, 200);
      expect((res.body['options'] as List).length, 1);
    });

    test('order: 201 with absent success field counts as success', () async {
      final c = clientReturning(201, jsonEncode({'orderId': 'o1'}));
      final res = await c.post('/orders/place', body: {});
      final ok = (res.statusCode == 200 || res.statusCode == 201) && (res.body is! Map || res.body['success'] != false);
      expect(ok, isTrue);
      expect(res.body['orderId'], 'o1');
    });
  });

  group('token refresh on 401', () {
    test('401 -> refresh succeeds -> original request retried & succeeds', () async {
      FlutterSecureStorage.setMockInitialValues({'access_token': 'old', 'refresh_token': 'r1'});
      var homepageCalls = 0;
      final c = ApiClient(
        httpClient: MockClient((req) async {
          if (req.url.path.endsWith('/auth/refresh')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'accessToken': 'new', 'refreshToken': 'r2'},
              }),
              200,
            );
          }
          homepageCalls++;
          // First call 401 (stale token); after refresh, succeed.
          return homepageCalls == 1
              ? http.Response('', 401)
              : http.Response(
                  jsonEncode({
                    'success': true,
                    'data': {'ok': true},
                  }),
                  200,
                );
        }),
      );

      final res = await c.get('/homepage');
      expect(res.statusCode, 200);
      expect(res.unwrapData(), {'ok': true});
      expect(homepageCalls, 2); // original + one retry
    });

    test('401 -> refresh fails -> SessionExpiredException', () async {
      FlutterSecureStorage.setMockInitialValues({'access_token': 'old', 'refresh_token': 'r1'});
      final c = ApiClient(
        httpClient: MockClient((req) async {
          if (req.url.path.endsWith('/auth/refresh')) {
            return http.Response('', 401); // refresh rejected
          }
          return http.Response('', 401);
        }),
      );
      await expectLater(c.get('/homepage'), throwsA(isA<SessionExpiredException>()));
    });

    test('401 with no refresh token -> SessionExpiredException (no refresh call)', () async {
      FlutterSecureStorage.setMockInitialValues({'access_token': 'old'});
      var refreshCalled = false;
      final c = ApiClient(
        httpClient: MockClient((req) async {
          if (req.url.path.endsWith('/auth/refresh')) refreshCalled = true;
          return http.Response('', 401);
        }),
      );
      await expectLater(c.get('/homepage'), throwsA(isA<SessionExpiredException>()));
      expect(refreshCalled, isFalse);
    });
  });
}
