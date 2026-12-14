import 'package:go_router/go_router.dart';
import 'package:gotland_frontend/data/article/article_repository.dart';
import 'package:gotland_frontend/data/article/search_service.dart';
import 'package:gotland_frontend/model/search_result.dart';
import 'package:gotland_frontend/service_locator.dart';
import 'package:gotland_frontend/ui/gotland_theme.dart';
import 'package:material_ui/material_ui.dart';

class AppNavDestination {
  const AppNavDestination({
    required this.label,
    required this.mobileLabel,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String mobileLabel;
  final IconData icon;
  final IconData selectedIcon;
}

/// Top-level responsive shell for Absolut Gotland.
///
/// Desktop (>= 720 px): Sticky white top bar with AG brand mark, hierarchical
/// nav links, search trigger, and primary phase-aware CTA.
/// Mobile (< 720 px): Slim top app bar (brand + search) paired with a bottom
/// NavigationBar aligned 1:1 with the router's shell branches.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<AppNavDestination> destinations = [
    AppNavDestination(
      label: 'Start',
      mobileLabel: 'Start',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavDestination(
      label: 'Allt om AG',
      mobileLabel: 'Allt om',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    AppNavDestination(
      label: 'Bokning',
      mobileLabel: 'Bokning',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number_rounded,
    ),
    AppNavDestination(
      label: 'Kontakt',
      mobileLabel: 'Kontakt',
      icon: Icons.mail_outline_rounded,
      selectedIcon: Icons.mail_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < GotlandTheme.mobileBreakpoint;

    if (isCompact) {
      return Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(57),
          child: _MobileHeaderBar(
            onBrandTap: () => _goBranch(0),
            onSearchTap: () => _openSearchDialog(context),
          ),
        ),
        body: navigationShell,
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: GotlandTheme.softGreenBorder)),
          ),
          child: NavigationBar(
            selectedIndex: _safeSelectedIndex,
            onDestinationSelected: _goBranch,
            destinations: [
              for (final dest in destinations)
                NavigationDestination(
                  icon: Icon(dest.icon),
                  selectedIcon: Icon(dest.selectedIcon),
                  label: dest.mobileLabel,
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(69),
        child: _DesktopHeaderBar(
          destinations: destinations,
          selectedIndex: _safeSelectedIndex,
          onSelect: _goBranch,
          onBrandTap: () => _goBranch(0),
          onSearchTap: () => _openSearchDialog(context),
          onPrimaryCtaTap: () => _goBranch(2),
        ),
      ),
      body: navigationShell,
    );
  }

  int get _safeSelectedIndex =>
      navigationShell.currentIndex.clamp(0, destinations.length - 1);

  void _goBranch(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  Future<void> _openSearchDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => const _QuickSearchDialog(),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.onTap, this.compact = false});

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badgeSize = compact ? 30.0 : 34.0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: badgeSize,
              height: badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: GotlandTheme.brandGreen,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'AG',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Absolut Gotland',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: GotlandTheme.brandGreenDark,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopHeaderBar extends StatelessWidget {
  const _DesktopHeaderBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.onBrandTap,
    required this.onSearchTap,
    required this.onPrimaryCtaTap,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onBrandTap;
  final VoidCallback onSearchTap;
  final VoidCallback onPrimaryCtaTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showSearchHint = width >= GotlandTheme.desktopBreakpoint;

    return Material(
      color: GotlandTheme.cardSurface,
      child: Container(
        height: 69,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: GotlandTheme.softGreenBorder)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: GotlandTheme.maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _BrandMark(onTap: onBrandTap),
                  const SizedBox(width: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: _DesktopNavItem(
                                label: destinations[i].label,
                                selected: i == selectedIndex,
                                onTap: () => onSelect(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: onSearchTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: showSearchHint ? 12 : 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: GotlandTheme.pageBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: GotlandTheme.softGreenBorderStrong),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_rounded, size: 18, color: GotlandTheme.textMuted),
                          if (showSearchHint) ...[
                            const SizedBox(width: 8),
                            const Text(
                              'Sök i guider & regler…',
                              style: TextStyle(fontSize: 13, color: GotlandTheme.textMuted),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onPrimaryCtaTap,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      minimumSize: const Size(0, 38),
                    ),
                    child: const Text('Boka lag'),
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

class _DesktopNavItem extends StatelessWidget {
  const _DesktopNavItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? GotlandTheme.softGreenSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? GotlandTheme.brandGreenDark : GotlandTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MobileHeaderBar extends StatelessWidget {
  const _MobileHeaderBar({
    required this.onBrandTap,
    required this.onSearchTap,
  });

  final VoidCallback onBrandTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GotlandTheme.cardSurface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 57,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: GotlandTheme.softGreenBorder)),
          ),
          child: Row(
            children: [
              _BrandMark(onTap: onBrandTap, compact: true),
              const Spacer(),
              IconButton(
                onPressed: onSearchTap,
                tooltip: 'Sök',
                icon: const Icon(Icons.search_rounded, color: GotlandTheme.brandGreenDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSearchDialog extends StatefulWidget {
  const _QuickSearchDialog();

  @override
  State<_QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends State<_QuickSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  List<SearchResult> _results = const [];
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) {
      setState(() {
        _results = const [];
        _searching = false;
      });
      return;
    }

    setState(() => _searching = true);
    try {
      final service = serviceLocator<SearchService>();
      final escaped = RegExp.escape(query);
      final matches = await service.search(escaped, DefaultAssetBundle.of(context));
      if (!mounted) return;
      setState(() {
        _results = matches;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _results = const [];
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final articles = serviceLocator<ArticleRepository>();

    return Dialog(
      backgroundColor: GotlandTheme.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        side: const BorderSide(color: GotlandTheme.softGreenBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 480),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('Sök på Absolut Gotland', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: 'Stäng',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _runSearch,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Sök efter stugor, regler, dagbiljett…',
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: _searching
                    ? const Center(child: CircularProgressIndicator())
                    : _controller.text.trim().length < 2
                        ? _QuickArticleSuggestions(
                            articles: articles,
                            onSelect: (articleId) {
                              Navigator.of(context).pop();
                              context.go('/article/$articleId');
                            },
                          )
                        : _results.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                child: Text(
                                  'Inga träffar för "${_controller.text.trim()}".',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: _results.length,
                                separatorBuilder: (_, _) => const Divider(height: 12),
                                itemBuilder: (context, index) {
                                  final item = _results[index];
                                  final title = articles.existsById(item.articleId)
                                      ? articles.getById(item.articleId).title
                                      : item.articleId;
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    title: Text(title, style: Theme.of(context).textTheme.titleSmall),
                                    subtitle: Text(
                                      '…${item.extract}…',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      context.go('/article/${item.articleId}');
                                    },
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickArticleSuggestions extends StatelessWidget {
  const _QuickArticleSuggestions({
    required this.articles,
    required this.onSelect,
  });

  final ArticleRepository articles;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final all = articles.getAll().toList(growable: false);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Snabblänkar', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final article in all)
              ActionChip(
                label: Text(article.title),
                onPressed: () => onSelect(article.id),
              ),
          ],
        ),
      ],
    );
  }
}
