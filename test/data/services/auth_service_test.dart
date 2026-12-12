import 'package:alertphone/core/network/api_exceptions.dart';
import 'package:alertphone/core/network/api_response.dart';
import 'package:alertphone/data/models/auth_session.dart';
import 'package:alertphone/data/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_test_helpers.dart';

void main() {
  group('AuthService', () {
    test('logs in without auth and stores tokens securely', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'accessToken': 'access-token',
          'refreshToken': 'refresh-token',
        }),
      );
      final tokenStorage = FakeTokenStorage();
      final client = createApiClient(adapter, tokenStorage: tokenStorage);
      final authService = AuthService(client, tokenStorage);

      final response = await authService.login(
        username: 'demo-user',
        password: 'demo-password',
      );

      expect(response, isA<ApiSuccess<AuthSession>>());
      expect(tokenStorage.accessToken, 'access-token');
      expect(tokenStorage.refreshToken, 'refresh-token');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/login');
      expect(request.data, {
        'username': 'demo-user',
        'password': 'demo-password',
      });
      expect(
        request.headers.keys.any((key) => key.toLowerCase() == 'authorization'),
        isFalse,
      );

      client.close();
    });

    test('does not save tokens when login fails', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'message': 'Invalid credentials',
          'errors': {
            'username': ['Unknown user'],
          },
        }, statusCode: 401),
      );
      final tokenStorage = FakeTokenStorage();
      final client = createApiClient(adapter, tokenStorage: tokenStorage);
      final authService = AuthService(client, tokenStorage);

      final response = await authService.login(
        username: 'bad-user',
        password: 'bad-password',
      );

      expect(response, isA<ApiFailure<AuthSession>>());
      expect(
        (response as ApiFailure<AuthSession>).error,
        isA<UnauthorizedException>(),
      );
      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);

      client.close();
    });

    test('reports session presence and clears it on logout', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'ok': true}),
      );
      final tokenStorage = FakeTokenStorage(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      );
      final client = createApiClient(adapter, tokenStorage: tokenStorage);
      final authService = AuthService(client, tokenStorage);

      expect(await authService.hasSession(), isTrue);

      await authService.logout();

      expect(await authService.hasSession(), isFalse);
      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);
      expect(tokenStorage.clearCount, 1);

      client.close();
    });
  });
}
