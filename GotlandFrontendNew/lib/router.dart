import 'package:go_router/go_router.dart';
import 'package:gotland_frontend/data/article/article_repository.dart';
import 'package:gotland_frontend/service_locator.dart';
import 'package:gotland_frontend/ui/app_scaffold.dart';
import 'package:gotland_frontend/ui/article/article_page.dart';
import 'package:gotland_frontend/ui/gotland_theme.dart';
import 'package:gotland_frontend/ui/start/start_page.dart';
import 'package:material_ui/material_ui.dart';

final _routerKey = GlobalKey<NavigatorState>();

// See: https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html
final router = GoRouter(
  initialLocation: '/',
  navigatorKey: _routerKey,
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Sidan hittades inte', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Adressen "${state.uri.path}" finns inte på Absolut Gotland.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Till startsidan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, route, navigationShell) {
        return AppScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const StartPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/article',
              builder: (context, state) => const _AboutHubPlaceholderPage(),
            ),
            GoRoute(
              path: '/article/:articleId',
              builder: (context, state) => ArticlePage(articleId: state.pathParameters['articleId']!),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/booking',
              builder: (context, state) => const _SectionPlaceholderPage(
                title: 'Bokning & Priser',
                description:
                    'Dynamisk bokningsstatus och stugpriser från API kopplas in här i fas 1 och fas 5.',
                actionLabel: 'Läs hur bokningen går till',
                actionRoute: '/article/$ARTICLE_BOOKING',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/contact',
              builder: (context, state) => const _SectionPlaceholderPage(
                title: 'Kontakt',
                description:
                    'Kontaktvägar, Gotlands studentkår Rindi, Sjöslagsgruppen och Kneippbyn byggs här i fas 5.',
                actionLabel: 'Till startsidan',
                actionRoute: '/',
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _AboutHubPlaceholderPage extends StatelessWidget {
  const _AboutHubPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    final articles = serviceLocator<ArticleRepository>().getAll().toList(growable: false);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GotlandTheme.maxProseWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Allt om Absolut Gotland', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Guider, regler, program och praktisk information inför och under AG.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              for (final article in articles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      title: Text(article.title, style: Theme.of(context).textTheme.titleMedium),
                      trailing: const Icon(Icons.arrow_forward_rounded, color: GotlandTheme.brandGreen),
                      onTap: () => context.go('/article/${article.id}'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionPlaceholderPage extends StatelessWidget {
  const _SectionPlaceholderPage({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionRoute,
  });

  final String title;
  final String description;
  final String actionLabel;
  final String actionRoute;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GotlandTheme.maxProseWidth),
          child: Card(
            color: GotlandTheme.softGreenSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
              side: const BorderSide(color: GotlandTheme.softGreenBorderStrong),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 10),
                  Text(description, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => context.go(actionRoute),
                    child: Text(actionLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
