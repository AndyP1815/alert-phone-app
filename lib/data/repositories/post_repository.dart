import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_response.dart';
import '../models/paged_posts.dart';
import '../models/post.dart';

class PostRepository {
  const PostRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ApiResponse<PagedPosts>> fetchPosts({
    int limit = 10,
    int skip = 0,
    CancelToken? cancelToken,
  }) {
    return _apiClient.get<PagedPosts>(
      ApiEndpoints.posts,
      queryParameters: {'limit': limit, 'skip': skip},
      cancelToken: cancelToken,
      decoder: PagedPosts.fromJson,
    );
  }

  Future<ApiResponse<PagedPosts>> searchPosts({
    required String query,
    int limit = 10,
    CancelToken? cancelToken,
  }) {
    return _apiClient.get<PagedPosts>(
      ApiEndpoints.searchPosts,
      queryParameters: {'q': query, 'limit': limit},
      cancelToken: cancelToken,
      decoder: PagedPosts.fromJson,
    );
  }

  Future<ApiResponse<Post>> fetchPost(int id, {CancelToken? cancelToken}) {
    return _apiClient.get<Post>(
      ApiEndpoints.post(id),
      cancelToken: cancelToken,
      decoder: Post.fromJson,
    );
  }

  Future<ApiResponse<Post>> createPost({
    required String title,
    required String body,
    required int userId,
    CancelToken? cancelToken,
  }) {
    return _apiClient.post<Post>(
      ApiEndpoints.addPost,
      data: {'title': title, 'body': body, 'userId': userId},
      cancelToken: cancelToken,
      decoder: Post.fromJson,
    );
  }
}
