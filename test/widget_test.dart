import 'dart:io';

import 'package:alertphone/core/theme/app_colors.dart';
import 'package:alertphone/core/theme/light_theme.dart';
import 'package:alertphone/features/article/article_page.dart';
import 'package:alertphone/features/home/data/mock_news_data.dart';
import 'package:alertphone/features/home/home_page.dart';
import 'package:alertphone/features/home/widgets/news_image.dart';
import 'package:alertphone/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final featured = MockNewsData.featuredArticle;
  final latestStories = MockNewsData.latestStories;

  Future<void> openFeaturedArticle(WidgetTester tester) async {
    await tester.tap(find.byKey(ValueKey('featured-article-${featured.id}')));
    await tester.pumpAndSettle();
  }

  testWidgets('homepage displays featured article and latest stories', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('ANN'), findsOneWidget);
    expect(find.text("Today's Headlines"), findsOneWidget);
    expect(find.text(featured.category), findsOneWidget);
    expect(find.text(featured.title), findsOneWidget);
    expect(find.text(featured.description), findsOneWidget);
    expect(find.text(featured.author), findsOneWidget);
    expect(find.image(AssetImage(featured.imageAsset)), findsOneWidget);

    for (final article in latestStories) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('latest-article-${article.id}')),
        300,
      );

      expect(find.text(article.category), findsOneWidget);
      expect(find.text(article.title), findsOneWidget);
      expect(find.image(AssetImage(article.imageAsset)), findsOneWidget);
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('all article images are valid local assets', (tester) async {
    for (final article in MockNewsData.allArticles) {
      expect(
        File(article.imageAsset).existsSync(),
        isTrue,
        reason: 'Missing local asset: ${article.imageAsset}',
      );

      final data = await rootBundle.load(article.imageAsset);
      expect(data.lengthInBytes, greaterThan(0));
    }
  });

  testWidgets('news image shows a themed fallback for missing assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: LightTheme.theme,
        home: const Scaffold(
          body: SizedBox(
            width: 320,
            height: 180,
            child: NewsImage(
              assetPath: 'assets/images/news/missing.png',
              semanticLabel: 'Missing test illustration',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Image unavailable'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('article cards and images expose semantic labels', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.button == true &&
            widget.properties.label == 'Read article: ${featured.title}',
      ),
      findsOneWidget,
    );

    final featuredImage = tester.widget<Image>(
      find.image(AssetImage(featured.imageAsset)),
    );
    expect(
      featuredImage.semanticLabel,
      'Editorial illustration for ${featured.title}',
    );

    final firstLatest = latestStories.first;
    await tester.scrollUntilVisible(
      find.byKey(ValueKey('latest-article-${firstLatest.id}')),
      300,
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.button == true &&
            widget.properties.label == 'Read article: ${firstLatest.title}',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Image>(find.image(AssetImage(firstLatest.imageAsset)))
          .semanticLabel,
      'Thumbnail illustration for ${firstLatest.title}',
    );
  });

  testWidgets('featured article opens its detail page and back returns home', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await openFeaturedArticle(tester);

    expect(find.byType(ArticlePage), findsOneWidget);
    final page = tester.widget<ArticlePage>(find.byType(ArticlePage));
    expect(page.article.id, featured.id);
    expect(find.text(featured.title), findsOneWidget);
    expect(find.text(featured.subtitle), findsOneWidget);
    expect(find.text(featured.author), findsOneWidget);
    expect(find.image(AssetImage(featured.imageAsset)), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark article'));
    await tester.pump();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.scrollUntilVisible(find.text(featured.content.first), 300);
    expect(find.text(featured.content.first), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ArticlePage), findsNothing);
    expect(find.text("Today's Headlines"), findsOneWidget);
  });

  testWidgets('every latest story opens the correct article', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    for (final article in latestStories) {
      final itemFinder = find.byKey(ValueKey('latest-article-${article.id}'));
      await tester.scrollUntilVisible(itemFinder, 300);
      await tester.ensureVisible(itemFinder);
      await tester.pumpAndSettle();
      await tester.tap(itemFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ArticlePage), findsOneWidget);
      final page = tester.widget<ArticlePage>(find.byType(ArticlePage));
      expect(page.article.id, article.id);
      expect(find.text(article.title), findsOneWidget);
      expect(find.image(AssetImage(article.imageAsset)), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ArticlePage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
    }
  });

  testWidgets('theme toggle switches between light and dark', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const MyApp());

    ThemeMode currentMode() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode ??
        ThemeMode.system;

    expect(currentMode(), ThemeMode.system);

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(currentMode(), ThemeMode.dark);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(currentMode(), ThemeMode.light);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });

  testWidgets('light and dark themes apply to home and article pages', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    var homeTheme = Theme.of(tester.element(find.text("Today's Headlines")));
    expect(homeTheme.brightness, Brightness.light);
    expect(homeTheme.scaffoldBackgroundColor, AppColors.lightBackground);

    await openFeaturedArticle(tester);
    var articleTheme = Theme.of(tester.element(find.byType(ArticlePage)));
    expect(articleTheme.brightness, Brightness.light);
    expect(articleTheme.scaffoldBackgroundColor, AppColors.lightBackground);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();

    homeTheme = Theme.of(tester.element(find.text("Today's Headlines")));
    expect(homeTheme.brightness, Brightness.dark);
    expect(homeTheme.scaffoldBackgroundColor, AppColors.darkBackground);

    await openFeaturedArticle(tester);
    articleTheme = Theme.of(tester.element(find.byType(ArticlePage)));
    expect(articleTheme.brightness, Brightness.dark);
    expect(articleTheme.scaffoldBackgroundColor, AppColors.darkBackground);
  });
}
