import '../models/news_article.dart';

class MockNewsData {
  MockNewsData._();

  static final NewsArticle featuredArticle = NewsArticle(
    id: 'global-journalism',
    category: 'WORLD NEWS',
    title: 'A New Chapter in Global Journalism',
    subtitle:
        'Newsrooms are rethinking how they reach readers, and the change is '
        'happening one thoughtful story at a time.',
    description:
        'Thoughtful reporting and perspectives that matter in today\'s '
        'changing world.',
    imageAsset: 'assets/images/news/featured_global_journalism.png',
    author: 'By Editorial Team',
    publishedAt: DateTime(2026, 12, 11),
    readingTime: '5 MIN READ',
    imageCaption:
        'Placeholder artwork for ANN. Replace with commissioned editorial '
        'photography before publication.',
    content: [
      'For much of the past decade, the conversation about journalism focused '
          'on speed. Who could publish first, who could summarize fastest, and '
          'who could hold attention for the longest stretch of an endless '
          'scroll. This year, a quieter question has begun to take its place: '
          'what does reporting actually leave behind?',
      'Across newsrooms large and small, editors are investing in slower '
          'forms of storytelling. Long-form features, deliberate explainers, '
          'and local reporting projects are being treated not as expensive '
          'extras, but as the foundation of a durable relationship with '
          'readers. The shift is practical as much as it is philosophical.',
      'The most ambitious experiments begin with listening. Newsrooms are '
          'sending reporters back to the neighborhoods they cover, hosting '
          'open conversations, and asking readers which questions remain '
          'unanswered. The resulting stories are less reactive, but they '
          'often travel further because they speak to lived experience.',
      'There is no single model for this new chapter. Some publications are '
          'rebuilding around newsletters and direct support. Others are '
          'forming cooperatives or sharing resources with independent '
          'outlets. What connects them is a willingness to measure success in '
          'trust rather than clicks.',
      'The work is not finished, and the pressures of the industry have not '
          'disappeared. Still, there is a growing sense that journalism is '
          'entering a more deliberate era, one in which the most valuable '
          'story is the one a reader carries with them long after the page is '
          'closed.',
    ],
  );

  static final List<NewsArticle> latestStories = [
    NewsArticle(
      id: 'personal-web',
      category: 'TECHNOLOGY',
      title: 'The Quiet Return of the Personal Web',
      subtitle:
          'A new generation of writers is choosing small, independent sites '
          'over the pressure of the feed.',
      description:
          'Independent blogs and tiny online communities are finding a '
          'devoted audience again.',
      imageAsset: 'assets/images/news/latest_personal_web.png',
      author: 'By Mara Ellison',
      publishedAt: DateTime(2026, 12, 10),
      readingTime: '4 MIN READ',
      imageCaption:
          'Placeholder artwork for ANN. Replace with commissioned editorial '
          'photography before publication.',
      content: [
        'The personal website was once the center of online life: a corner of '
            'the internet shaped by one person, updated on their own schedule. '
            'Social platforms made that kind of publishing feel unnecessary, '
            'then exhausting. Now, a small but growing group of writers is '
            'returning to the practice.',
        'The new personal web is less polished than its predecessor and more '
            'intentional. Visitors find reading lists, short essays, photo '
            'journals, and links collected by hand. There are no algorithms '
            'deciding what appears next, only the interests of the person who '
            'built the page.',
        'For readers, the appeal is partly about attention. A personal site '
            'has edges. When the last post ends, the experience ends. That '
            'sense of completion can feel radical after years of infinite '
            'feeds, and it is drawing people back to slower forms of reading.',
        'No one expects the personal web to replace the platforms that came '
            'after it. But its quiet revival suggests that small spaces still '
            'matter, and that the most memorable corners of the internet are '
            'often the ones built with care by a single person.',
      ],
    ),
    NewsArticle(
      id: 'quiet-masterpieces',
      category: 'CULTURE',
      title: 'A Season of Small, Quiet Masterpieces',
      subtitle:
          'In galleries and small theaters, modest works are earning the '
          'loudest praise.',
      description:
          'This season belongs to intimate work that rewards patience rather '
          'than spectacle.',
      imageAsset: 'assets/images/news/latest_quiet_masterpieces.png',
      author: 'By Jonah Reed',
      publishedAt: DateTime(2026, 12, 9),
      readingTime: '3 MIN READ',
      imageCaption:
          'Placeholder artwork for ANN. Replace with commissioned editorial '
          'photography before publication.',
      content: [
        'The season opened without the usual fanfare. There were no enormous '
            'installations or headline-grabbing premieres, only a handful of '
            'small shows tucked into side streets and second-floor studios. '
            'By the end of the first week, those were the rooms people were '
            'talking about.',
        'What links the work is a shared suspicion of excess. A painter '
            'spends an entire canvas on the way late light falls across a '
            'table. A playwright builds ninety minutes from four characters '
            'and a single afternoon. The restraint is not minimalism for its '
            'own sake; it is an invitation to look closer.',
        'Audiences appear ready for that invitation. In a culture saturated '
            'with spectacle, small works offer something increasingly rare: '
            'the chance to sit with an idea without being told how to feel '
            'about it. The reward is not immediate, and that is precisely the '
            'point.',
        'The season may be quiet, but it is not minor. These are the works '
            'that tend to stay with us, resurfacing months later in an '
            'unexpected thought or a changed way of seeing. Their scale is '
            'small; their reach is not.',
      ],
    ),
    NewsArticle(
      id: 'deep-ocean',
      category: 'SCIENCE',
      title: 'What the Deep Ocean Still Keeps Hidden',
      subtitle:
          'New tools are illuminating the planet\'s least explored '
          'ecosystem, and revealing how much remains unknown.',
      description:
          'Researchers are mapping a world that begins where sunlight ends.',
      imageAsset: 'assets/images/news/latest_deep_ocean.png',
      author: 'By Lena Ortiz',
      publishedAt: DateTime(2026, 12, 8),
      readingTime: '6 MIN READ',
      imageCaption:
          'Placeholder artwork for ANN. Replace with commissioned editorial '
          'photography before publication.',
      content: [
        'Below the reach of sunlight, the ocean becomes another planet. '
            'Pressure rises, temperatures fall, and familiar rules of life '
            'give way to adaptations that still surprise researchers. Every '
            'expedition returns with species that have no name yet.',
        'New autonomous vehicles are making that exploration cheaper and more '
            'patient. Instead of brief dives from a ship, they can linger for '
            'weeks, recording sound, temperature, and movement across a '
            'landscape few humans will ever see directly.',
        'The emerging picture is one of connection. Deep-sea communities '
            'depend on particles falling from above and on currents that '
            'carry nutrients across vast distances. What happens at the '
            'surface does not stay there, and what happens below eventually '
            'reaches us.',
        'That interdependence makes the ocean\'s unknowns urgent. Mining, '
            'warming, and pollution are arriving faster than the science can '
            'map the ecosystems they affect. Researchers argue that humility '
            'should guide the next decade of exploration.',
        'The deep ocean is not a frontier to conquer, but a system to '
            'understand. Each new map reveals a little more, and each '
            'revelation makes clear how much remains hidden beneath the '
            'surface.',
      ],
    ),
  ];

  static final List<NewsArticle> allArticles = [
    featuredArticle,
    ...latestStories,
  ];
}
