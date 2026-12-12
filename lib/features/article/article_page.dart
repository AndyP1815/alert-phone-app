import 'package:material_ui/material_ui.dart';

import '../home/models/news_article.dart';
import '../home/widgets/news_image.dart';

class ArticlePage extends StatefulWidget {
  final NewsArticle article;

  const ArticlePage({super.key, required this.article});

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  String _formatDate(BuildContext context) {
    return MaterialLocalizations.of(context)
        .formatMediumDate(widget.article.publishedAt)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final article = widget.article;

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
        actions: [],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
              children: [
                Text(
                  article.categories.join(', '),
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurface,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  article.title,
                  style: textTheme.headlineLarge?.copyWith(
                    fontSize: 38,
                    height: 1.14,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 14),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      article.author,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '•',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _formatDate(context),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '•',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Priority: ${article.priority}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '(${article.reasoning})',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: NewsImage(
                      assetPath: article.imageAsset,
                      semanticLabel: 'Hero illustration for ${article.title}',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                for (final paragraph in article.content)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(paragraph, style: textTheme.bodyLarge),
                  ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'ANN',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
