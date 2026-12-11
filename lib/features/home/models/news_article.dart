class NewsArticle {
  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String description;
  final String imageAsset;
  final String author;
  final DateTime publishedAt;
  final String readingTime;
  final List<String> content;
  final String? imageCaption;

  const NewsArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageAsset,
    required this.author,
    required this.publishedAt,
    required this.readingTime,
    required this.content,
    this.imageCaption,
  });
}
