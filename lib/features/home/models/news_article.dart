class NewsArticle {
  final String id;
  final List<String> categories;
  final String title;
  final String imageAsset;
  final String author;
  final DateTime publishedAt;
  final int priority;
  final String reasoning;
  final List<String> content;

  const NewsArticle({
    required this.id,
    required this.categories,
    required this.title,
    required this.imageAsset,
    required this.author,
    required this.publishedAt,
    required this.priority,
    required this.reasoning,
    required this.content,
  });
}