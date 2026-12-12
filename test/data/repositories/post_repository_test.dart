import 'package:alertphone/core/network/api_exceptions.dart';
import 'package:alertphone/core/network/api_response.dart';
import 'package:alertphone/data/models/paged_posts.dart';
import 'package:alertphone/data/models/post.dart';
import 'package:alertphone/data/repositories/post_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_test_helpers.dart';

void main() {
  group('PostRepository', () {
    test('fetches and parses a paged post list', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'posts': [
            {
              'id': 1,
              'title': 'First post',
              'body': 'First body',
              'userId': 4,
              'tags': ['news'],
            },
            {
              'id': 2,
              'title': 'Second post',
              'body': 'Second body',
              'userId': 5,
              'tags': <String>[],
            },
          ],
          'total': 2,
          'skip': 0,
          'limit': 10,
        }),
      );
      final client = createApiClient(adapter);
      final repository = PostRepository(client);

      final response = await repository.fetchPosts(limit: 10, skip: 0);

      expect(response, isA<ApiSuccess<PagedPosts>>());
      final pagedPosts = (response as ApiSuccess<PagedPosts>).data;
      expect(pagedPosts.posts, hasLength(2));
      expect(pagedPosts.posts.first.title, 'First post');
      expect(pagedPosts.posts.first.tags, ['news']);
      expect(pagedPosts.total, 2);
      expect(adapter.requests.single.uri.path, '/posts');
      expect(adapter.requests.single.uri.queryParameters['limit'], '10');
      expect(adapter.requests.single.uri.queryParameters['skip'], '0');

      client.close();
    });

    test('forwards the search query', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'posts': [
            {'id': 3, 'title': 'Love', 'body': 'Body', 'userId': 1},
          ],
          'total': 1,
          'skip': 0,
          'limit': 10,
        }),
      );
      final client = createApiClient(adapter);
      final repository = PostRepository(client);

      final response = await repository.searchPosts(query: 'love');

      expect(response, isA<ApiSuccess<PagedPosts>>());
      final request = adapter.requests.single;
      expect(request.uri.path, '/posts/search');
      expect(request.uri.queryParameters['q'], 'love');

      client.close();
    });

    test('sends a JSON body when creating a post', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async => jsonResponse({
          'id': 251,
          'title': 'Created',
          'body': 'Created body',
          'userId': 1,
        }),
      );
      final client = createApiClient(adapter);
      final repository = PostRepository(client);

      final response = await repository.createPost(
        title: 'Created',
        body: 'Created body',
        userId: 1,
      );

      expect(response, isA<ApiSuccess<Post>>());
      expect((response as ApiSuccess<Post>).data.id, 251);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/posts/add');
      expect(request.data, {
        'title': 'Created',
        'body': 'Created body',
        'userId': 1,
      });

      client.close();
    });

    test('returns a typed failure for missing posts', () async {
      final adapter = FakeHttpClientAdapter(
        (_) async =>
            jsonResponse({'message': 'Post not found'}, statusCode: 404),
      );
      final client = createApiClient(adapter);
      final repository = PostRepository(client);

      final response = await repository.fetchPost(999999);

      expect(response, isA<ApiFailure<Post>>());
      final failure = response as ApiFailure<Post>;
      expect(failure.error, isA<NotFoundException>());
      expect(failure.error.statusCode, 404);

      client.close();
    });
  });
}
