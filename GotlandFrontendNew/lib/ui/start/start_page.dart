import 'package:go_router/go_router.dart';
import 'package:gotland_frontend/data/article/article_repository.dart';
import 'package:gotland_frontend/ui/gotland_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Phase 0 scaffold of the compact-hero + state-aware bento Start page.
///
/// Phase 1/5 will bind the status tile, cabin price range, and news feed to
/// `/api/event/active`, `/api/cabins/active`, and `/api/posts/window`.
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GotlandTheme.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= GotlandTheme.mobileBreakpoint;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CompactHero(),
                  const SizedBox(height: 20),
                  if (isWide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _PrimaryStatusCard(onBookingTap: () => context.go('/booking'))),
                        const SizedBox(width: 14),
                        const Expanded(flex: 5, child: _VenueHighlightCard()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: _InfoBentoCard(
                            eyebrow: 'Boende (kat. 0–5)',
                            headline: 'Stugor & priser',
                            body: 'Jämför boendekategorier, frukost och dagbiljetter inför lagbokningen.',
                            actionLabel: 'Till bokning & priser',
                            onTap: () => context.go('/booking'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 5,
                          child: _InfoBentoCard(
                            eyebrow: 'Praktisk guide',
                            headline: 'Regler & hur bokningen går till',
                            body: 'Lagledarens ansvar, kostalternativ, resa till Kneippbyn och incheckning.',
                            actionLabel: 'Läs bokningsguiden',
                            onTap: () => context.go('/article/$ARTICLE_BOOKING'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              _CompactUtilityCard(
                                title: 'Regler på AG',
                                subtitle: 'Bra att veta på området',
                                onTap: () => context.go('/article/$ARTICLE_RULES'),
                              ),
                              const SizedBox(height: 14),
                              _SosUtilityCard(onTap: () => context.go('/contact')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Priority-ordered mobile stack: status -> guides -> venue -> utility
                    _PrimaryStatusCard(onBookingTap: () => context.go('/booking')),
                    const SizedBox(height: 12),
                    _InfoBentoCard(
                      eyebrow: 'Boende (kat. 0–5)',
                      headline: 'Stugor & priser',
                      body: 'Jämför boendekategorier, frukost och dagbiljetter inför lagbokningen.',
                      actionLabel: 'Till bokning & priser',
                      onTap: () => context.go('/booking'),
                    ),
                    const SizedBox(height: 12),
                    _InfoBentoCard(
                      eyebrow: 'Praktisk guide',
                      headline: 'Regler & hur bokningen går till',
                      body: 'Lagledarens ansvar, kostalternativ, resa till Kneippbyn och incheckning.',
                      actionLabel: 'Läs bokningsguiden',
                      onTap: () => context.go('/article/$ARTICLE_BOOKING'),
                    ),
                    const SizedBox(height: 12),
                    const _VenueHighlightCard(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CompactUtilityCard(
                            title: 'Regler på AG',
                            subtitle: 'Områdesregler',
                            onTap: () => context.go('/article/$ARTICLE_RULES'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SosUtilityCard(onTap: () => context.go('/contact')),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CompactHero extends StatelessWidget {
  const _CompactHero();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: GotlandTheme.softGreenBadge,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: GotlandTheme.brandGreenBright),
              SizedBox(width: 7),
              Text(
                'Kneippbyn • Gotland',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: GotlandTheme.brandGreenDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text('Välkommen till Absolut Gotland', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Sveriges största studentfestival på Kneippbyn. Här samlas bokning, boendekategorier, schema och senaste nyheterna.',
            style: textTheme.bodyLarge?.copyWith(color: GotlandTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _PrimaryStatusCard extends StatelessWidget {
  const _PrimaryStatusCard({required this.onBookingTap});

  final VoidCallback onBookingTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: GotlandTheme.softGreenSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        side: const BorderSide(color: GotlandTheme.softGreenBorderStrong),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EVENTSTATUS',
              style: textTheme.labelMedium?.copyWith(
                color: GotlandTheme.brandGreen,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Text('Förbered ditt lag inför årets AG', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'En bokning omfattar 1–20 deltagare med en lagledare. Status och nedräkning uppdateras automatiskt när boknings-API:t kopplas in.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(
                  onPressed: onBookingTap,
                  child: const Text('Gå till bokning'),
                ),
                OutlinedButton(
                  onPressed: () => context.go('/article/$ARTICLE_BOOKING'),
                  child: const Text('Så fungerar bokningen'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueHighlightCard extends StatelessWidget {
  const _VenueHighlightCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
      child: Container(
        constraints: const BoxConstraints(minHeight: 204),
        decoration: BoxDecoration(
          border: Border.all(color: GotlandTheme.softGreenBorderStrong),
          borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GotlandTheme.brandGreenDark,
              GotlandTheme.brandGreen,
              Color(0xFF3E9B62),
            ],
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Områdeskarta & foton',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: GotlandTheme.brandGreenDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kneippbyn • Visby',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: GotlandTheme.brandGreenDark,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Plats för festivalbild eller interaktiv områdeskarta direkt i griden.',
                    style: TextStyle(fontSize: 12.5, color: GotlandTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBentoCard extends StatelessWidget {
  const _InfoBentoCard({
    required this.eyebrow,
    required this.headline,
    required this.body,
    required this.actionLabel,
    required this.onTap,
  });

  final String eyebrow;
  final String headline;
  final String body;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(headline, style: textTheme.titleLarge?.copyWith(color: GotlandTheme.brandGreenDark)),
              const SizedBox(height: 8),
              Text(body, style: textTheme.bodyMedium),
              const SizedBox(height: 14),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel,
                    style: textTheme.labelLarge?.copyWith(color: GotlandTheme.brandGreen),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: GotlandTheme.brandGreen),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactUtilityCard extends StatelessWidget {
  const _CompactUtilityCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SosUtilityCard extends StatelessWidget {
  const _SosUtilityCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: GotlandTheme.sosSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        side: const BorderSide(color: GotlandTheme.sosBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GotlandTheme.cardRadius),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SOS & Sjukvård',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: GotlandTheme.sosAccent,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Jour & kontaktinfo',
                  style: TextStyle(fontSize: 12.5, color: GotlandTheme.sosText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
