import '../../core/utils/json_parsing.dart';

class Post {
  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    this.tags = const [],
  });

  final int id;
  final String title;
  final String body;
  final int userId;
  final List<String> tags;

  factory Post.fromJson(Object? json) {
    final map = asJsonObject(json);
    return Post(
      id: asInt(map['id']),
      title: asString(map['title']),
      body: asString(map['body']),
      userId: asInt(map['userId'] ?? map['user_id']),
      tags: asStringList(map['tags']),
    );
  }
}
