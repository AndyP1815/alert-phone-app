import 'dart:async';

import 'package:alertphone/core/network/api_exceptions.dart';
import 'package:alertphone/core/network/api_response.dart';
import 'package:alertphone/core/utils/json_parsing.dart';
import 'package:alertphone/data/models/post.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_test_helpers.dart';

void main() {
  group('ApiClient', () {
    test('returns typed success and forwards query parameters', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'posts': [
            {'id': 1, 'title': 'One', 'body': 'Body', 'userId': 7},
          ],
          'total': 1,
          'skip': 2,
          'limit': 5,
        }),
      );
      final client = createApiClient(adapter);

      final response = await client.get<Map<String, dynamic>>(
        '/posts',
        queryParameters: {'limit': 5, 'skip': 2},
        decoder: asJsonObject,
      );

      expect(response, isA<ApiSuccess<Map<String, dynamic>>>());
      final success = response as ApiSuccess<Map<String, dynamic>>;
      expect(success.data['total'], 1);
      expect(success.statusCode, 200);

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.queryParameters['limit'], '5');
      expect(request.uri.queryParameters['skip'], '2');

      client.close();
    });

    test('forwards a JSON POST body and returns a typed model', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'id': 101,
          'title': 'Created title',
          'body': 'Created body',
          'userId': 7,
        }),
      );
      final client = createApiClient(adapter);
      const body = {
        'title': 'Created title',
        'body': 'Created body',
        'userId': 7,
      };

      final response = await client.post<Post>(
        '/posts/add',
        data: body,
        decoder: Post.fromJson,
      );

      expect(response, isA<ApiSuccess<Post>>());
      final post = (response as ApiSuccess<Post>).data;
      expect(post.id, 101);
      expect(post.title, 'Created title');
      expect(post.userId, 7);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.data, body);

      client.close();
    });

    test('maps validation failures and preserves field messages', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'message': 'Validation failed',
          'errors': {
            'title': ['Title is required'],
            'body': ['Body is too short'],
          },
        }, statusCode: 400),
      );
      final client = createApiClient(adapter);

      final response = await client.post<Post>(
        '/posts/add',
        data: const {},
        decoder: Post.fromJson,
      );

      expect(response, isA<ApiFailure<Post>>());
      final failure = response as ApiFailure<Post>;
      expect(failure.error, isA<ValidationException>());
      expect(failure.error.message, 'Validation failed');
      expect(failure.error.serverMessage, 'Validation failed');
      expect(failure.error.fieldErrors['title'], ['Title is required']);
      expect(failure.error.fieldErrors['body'], ['Body is too short']);
      expect(failure.statusCode, 400);

      client.close();
    });

    test('maps non-2xx responses without exposing DioException', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async =>
            jsonResponse({'message': 'Post not found'}, statusCode: 404),
      );
      final client = createApiClient(adapter);

      final response = await client.get<Post>(
        '/posts/999999',
        decoder: Post.fromJson,
      );

      expect(response, isA<ApiFailure<Post>>());
      final error = (response as ApiFailure<Post>).error;
      expect(error, isA<NotFoundException>());
      expect(error.statusCode, 404);
      expect(error.toString(), isNot(contains('DioException')));
      expect(error.toString(), error.message);

      client.close();
    });

    test('returns a typed cancellation failure', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'ok': true}),
      );
      final client = createApiClient(adapter);
      final cancelToken = CancelToken()..cancel('test cancellation');

      final response = await client.get<Object?>(
        '/posts',
        cancelToken: cancelToken,
        decoder: (json) => json,
      );

      expect(response, isA<ApiFailure<Object?>>());
      expect(
        (response as ApiFailure<Object?>).error,
        isA<RequestCancelledException>(),
      );
      expect(adapter.callCount, 0);

      client.close();
    });

    test('skipAuth removes Authorization and never refreshes', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({'message': 'Unauthorized'}, statusCode: 401),
      );
      final tokenStorage = FakeTokenStorage(accessToken: 'stored-token');
      var expiredCount = 0;
      final refreshStrategy = FakeRefreshStrategy(() async => 'new-token');
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
        onSessionExpired: () => expiredCount++,
      );

      final response = await client.post<Object?>(
        '/auth/login',
        data: const {'username': 'user', 'password': 'secret'},
        headers: {'Authorization': 'Bearer manual-token'},
        skipAuth: true,
        decoder: (json) => json,
      );

      expect(response, isA<ApiFailure<Object?>>());
      expect(adapter.callCount, 1);
      expect(refreshStrategy.callCount, 0);
      expect(expiredCount, 0);
      expect(tokenStorage.clearCount, 0);

      final headers = adapter.requests.single.headers;
      expect(
        headers.keys.any((key) => key.toLowerCase() == 'authorization'),
        isFalse,
      );

      client.close();
    });

    test('never retries login or refresh endpoints', () async {
      for (final path in ['/auth/login', '/auth/refresh']) {
        final adapter = FakeHttpClientAdapter(
          (_) async =>
              jsonResponse({'message': 'Unauthorized'}, statusCode: 401),
        );
        final tokenStorage = FakeTokenStorage(accessToken: 'stored-token');
        final refreshStrategy = FakeRefreshStrategy(() async => 'new-token');
        final client = createApiClient(
          adapter,
          tokenStorage: tokenStorage,
          refreshStrategy: refreshStrategy,
        );

        final response = await client.post<Object?>(
          path,
          data: const {},
          skipAuth: true,
          decoder: (json) => json,
        );

        expect(response, isA<ApiFailure<Object?>>());
        expect(adapter.callCount, 1, reason: path);
        expect(refreshStrategy.callCount, 0, reason: path);

        client.close();
      }
    });

    test('shares concurrent refreshes and retries each request once', () async {
      var unauthorizedCount = 0;
      final bothUnauthorized = Completer<void>();
      final adapter = FakeHttpClientAdapter((request) async {
        final authorization = request.headers['Authorization'];
        if (authorization == 'Bearer fresh-token') {
          return jsonResponse({'ok': true});
        }

        unauthorizedCount++;
        if (unauthorizedCount == 2) {
          bothUnauthorized.complete();
        }
        return jsonResponse({'message': 'Expired'}, statusCode: 401);
      });

      final refreshStrategy = FakeRefreshStrategy(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return 'fresh-token';
      });
      final tokenStorage = FakeTokenStorage(accessToken: 'stale-token');
      final client = createApiClient(
        adapter,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
      );

      final first = client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );
      final second = client.get<Map<String, dynamic>>(
        '/profile',
        decoder: asJsonObject,
      );

      await bothUnauthorized.future;
      final responses = await Future.wait([first, second]);

      expect(responses.every((response) => response is ApiSuccess), isTrue);
      expect(adapter.callCount, 4);
      expect(refreshStrategy.callCount, 1);

      client.close();
    });
  });
}
