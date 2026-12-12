import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../article/article_page.dart';
import 'data/mock_news_data.dart';
import 'models/news_article.dart';
import 'widgets/featured_news_card.dart';
import 'widgets/news_list_item.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenApiDemo;

  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.onOpenApiDemo,
  });

  String _formatDate(BuildContext context) {
    return MaterialLocalizations.of(context)
        .formatFullDate(DateTime.now())
        .toUpperCase();
  }

  void _openArticle(BuildContext context, NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ArticlePage(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final featuredArticle = MockNewsData.featuredArticle;
    final latestStories = MockNewsData.latestStories;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/icons/app_icon_foreground.png',
              height: 32,
              width: 32,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.newspaper_outlined,
                  size: 32,
                  color: colors.onSurface,
                );
              },
            ),
            const SizedBox(width: 10),
            const Text('ANN'),
          ],
        ),
        actions: [
          if (kDebugMode)
            IconButton(
              onPressed: onOpenApiDemo,
              tooltip: 'API demo',
              icon: const Icon(Icons.cloud_outlined),
            ),
          IconButton(
            onPressed: onToggleTheme,
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              children: [
                Text(
                  _formatDate(context),
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text("Today's Headlines", style: textTheme.headlineLarge),
                const SizedBox(height: 24),
                FeaturedNewsCard(
                  key: ValueKey('featured-article-${featuredArticle.id}'),
                  article: featuredArticle,
                  onTap: () => _openArticle(context, featuredArticle),
                ),
                const SizedBox(height: 36),
                Text(
                  'LATEST STORIES',
                  style: textTheme.labelSmall?.copyWith(letterSpacing: 1.4),
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < latestStories.length; i++) ...[
                  if (i > 0) const Divider(),
                  NewsListItem(
                    key: ValueKey('latest-article-${latestStories[i].id}'),
                    article: latestStories[i],
                    onTap: () => _openArticle(context, latestStories[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
