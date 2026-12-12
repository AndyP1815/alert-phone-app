import '../../core/utils/json_parsing.dart';
import 'post.dart';

class PagedPosts {
  const PagedPosts({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  factory PagedPosts.fromJson(Object? json) {
    final map = asJsonObject(json);
    final posts = asJsonList(map['posts'])
        .map(Post.fromJson)
        .toList(growable: false);

    return PagedPosts(
      posts: posts,
      total: asInt(map['total'], fallback: posts.length),
      skip: asInt(map['skip']),
      limit: asInt(map['limit'], fallback: posts.length),
    );
  }
}
