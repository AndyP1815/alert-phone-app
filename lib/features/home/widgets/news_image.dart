import 'package:material_ui/material_ui.dart';

class NewsImage extends StatelessWidget {
  final String assetPath;
  final String semanticLabel;
  final BoxFit fit;

  const NewsImage({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stackTrace) {
        return _NewsImageFallback(semanticLabel: semanticLabel);
      },
    );
  }
}

class _NewsImageFallback extends StatelessWidget {
  final String semanticLabel;

  const _NewsImageFallback({required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      image: true,
      label: '$semanticLabel. Image unavailable.',
      child: ColoredBox(
        color: theme.cardColor,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  size: 28,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  'Image unavailable',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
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
