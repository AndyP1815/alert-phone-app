import 'package:alertphone/core/network/api_exceptions.dart';
import 'package:alertphone/core/network/api_response.dart';
import 'package:alertphone/core/utils/json_parsing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_test_helpers.dart';

void main() {
  group('AuthInterceptor', () {
    test('attaches a Bearer token to authenticated requests', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'ok': true}),
      );
      final tokenStorage = FakeTokenStorage(accessToken: 'access-token');
      final client = createApiClient(adapter, tokenStorage: tokenStorage);

      final response = await client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      expect(response, isA<ApiSuccess<Map<String, dynamic>>>());
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer access-token',
      );

      client.close();
    });

    test('refreshes an expired token and retries the request once', () async {
      final adapter = FakeHttpClientAdapter((request) async {
        if (request.headers['Authorization'] == 'Bearer fresh-token') {
          return jsonResponse({'ok': true});
        }
        return jsonResponse({'message': 'Expired'}, statusCode: 401);
      });
      final tokenStorage = FakeTokenStorage(accessToken: 'stale-token');
      final refreshStrategy = FakeRefreshStrategy(() async => 'fresh-token');
      var expiredCount = 0;
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
        onSessionExpired: () => expiredCount++,
      );

      final response = await client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      expect(response, isA<ApiSuccess<Map<String, dynamic>>>());
      expect(adapter.callCount, 2);
      expect(refreshStrategy.callCount, 1);
      expect(expiredCount, 0);
      expect(tokenStorage.clearCount, 0);
      expect(
        adapter.requests.last.headers['Authorization'],
        'Bearer fresh-token',
      );

      client.close();
    });

    test('clears tokens and expires the session when refresh fails', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'message': 'Expired'}, statusCode: 401),
      );
      final tokenStorage = FakeTokenStorage(
        accessToken: 'stale-token',
        refreshToken: 'refresh-token',
      );
      final refreshStrategy = FakeRefreshStrategy(() async => null);
      var expiredCount = 0;
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
        onSessionExpired: () => expiredCount++,
      );

      final response = await client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      expect(response, isA<ApiFailure<Map<String, dynamic>>>());
      expect(
        (response as ApiFailure<Map<String, dynamic>>).error,
        isA<UnauthorizedException>(),
      );
      expect(adapter.callCount, 1);
      expect(refreshStrategy.callCount, 1);
      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);
      expect(tokenStorage.clearCount, 1);
      expect(expiredCount, 1);

      client.close();
    });

    test('clears the session when no refresh strategy is configured', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'message': 'Expired'}, statusCode: 401),
      );
      final tokenStorage = FakeTokenStorage(accessToken: 'stale-token');
      var expiredCount = 0;
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        onSessionExpired: () => expiredCount++,
      );

      final response = await client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      expect(response, isA<ApiFailure<Map<String, dynamic>>>());
      expect(adapter.callCount, 1);
      expect(tokenStorage.clearCount, 1);
      expect(expiredCount, 1);

      client.close();
    });

    test('retries at most once after a successful refresh', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'message': 'Expired'}, statusCode: 401),
      );
      final tokenStorage = FakeTokenStorage(accessToken: 'stale-token');
      final refreshStrategy = FakeRefreshStrategy(() async => 'fresh-token');
      var expiredCount = 0;
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
        onSessionExpired: () => expiredCount++,
      );

      final response = await client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      expect(response, isA<ApiFailure<Map<String, dynamic>>>());
      expect(adapter.callCount, 2);
      expect(refreshStrategy.callCount, 1);
      expect(tokenStorage.clearCount, 1);
      expect(expiredCount, 1);

      client.close();
    });
  });
}
