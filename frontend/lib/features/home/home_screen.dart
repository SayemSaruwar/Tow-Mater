import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/providers.dart';
import '../assessments/assessment_resume.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _carouselController =
      PageController(viewportFraction: 0.80);
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  IconData _iconFor(DeviceType type) {
    switch (type) {
      case DeviceType.phone:
        return Symbols.smartphone;
      case DeviceType.laptop:
        return Symbols.laptop_mac;
      case DeviceType.tablet:
        return Symbols.tablet_mac;
      case DeviceType.appliance:
        return Symbols.kitchen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final assessmentProvider = context.watch<AssessmentProvider>();
    final marketplaceProvider = context.watch<MarketplaceProvider?>();
    final handlerProvider = context.watch<HandlerProvider?>();

    final normalized = _query.trim().toLowerCase();

    return Scaffold(
      body: TopSafe(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.sm,
                      vertical: Space.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.rust,
                      borderRadius: BorderRadius.circular(Radii.thumbnail),
                    ),
                    child: Text(
                      'TM',
                      style: textTheme.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text('Tow-Mater', style: textTheme.titleMedium),
                  ),
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: Icon(
                      Symbols.notifications,
                      size: Sizes.icon,
                      color: palette.ink,
                    ),
                    tooltip: 'Notifications',
                  ),
                ],
              ),
              const SizedBox(height: Space.md),
              Text('Assess it. Decide. Recover.', style: textTheme.headlineLarge),
              const SizedBox(height: Space.lg),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search devices, cases and handlers',
                  prefixIcon: const Icon(Symbols.search, size: Sizes.icon),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          tooltip: 'Clear search',
                          icon: const Icon(Symbols.close, size: Sizes.icon),
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: Space.lg),
              if (normalized.isNotEmpty)
                _buildSearchResults(
                  context,
                  query: normalized,
                  assessments: assessmentProvider.assessments,
                  cases: marketplaceProvider?.cases ?? const [],
                  handlers: handlerProvider?.handlers ?? const [],
                )
              else ...[
                _DiagnoseHeroCard(
                  onStart: () => context.go('/assess/new'),
                ),
                const SizedBox(height: Space.lg),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: DeviceType.values
                      .map(
                        (type) => AppChip(
                          label: type.label,
                          icon: _iconFor(type),
                          onTap: () =>
                              context.go('/assess/new?type=${type.name}'),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: Space.xl),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent assessments',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    AppButton.text(
                      label: 'See all',
                      onPressed: () => context.go('/assessments'),
                    ),
                  ],
                ),
                const SizedBox(height: Space.sm),
                _buildRecentAssessments(context, assessmentProvider),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentAssessments(
    BuildContext context,
    AssessmentProvider provider,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: Space.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.error != null) {
      return AppCard(
        child: Column(
          children: [
            Text(provider.error!.message, style: textTheme.bodyMedium),
            const SizedBox(height: Space.md),
            AppButton.secondary(
              label: 'Retry',
              expand: false,
              onPressed: provider.load,
            ),
          ],
        ),
      );
    }

    if (provider.assessments.isEmpty) {
      return AppCard(
        child: Text(
          'No assessments yet',
          style: textTheme.bodyMedium?.copyWith(color: palette.muted),
        ),
      );
    }

    final recent = provider.assessments.take(4).toList(growable: false);
    return SizedBox(
      height: 204,
      child: PageView.builder(
        controller: _carouselController,
        padEnds: false,
        itemCount: recent.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: Space.md),
            child: _buildAssessmentCard(context, recent[index], palette),
          );
        },
      ),
    );
  }

  Widget _buildAssessmentCard(
    BuildContext context,
    Assessment assessment,
    AppPalette palette,
  ) {
    final isCompleted = assessment.status == AssessmentStatus.completed;
    final verdict = assessment.verdict;
    VerdictOption? chosen;
    if (verdict != null) {
      final route = verdict.selectedRoute ?? verdict.recommendedOption.routeType;
      chosen = verdict.options.firstWhere(
        (o) => o.routeType == route,
        orElse: () => verdict.recommendedOption,
      );
    }

    final String statusText;
    final String amountOrAction;
    if (isCompleted) {
      if (assessment.recoveredBdt != null) {
        statusText = assessment.outcomeText ?? 'Completed';
        amountOrAction = formatTaka(assessment.recoveredBdt!);
      } else if (chosen != null) {
        statusText = chosen.routeType.label;
        amountOrAction = formatTakaRange(chosen.minBdt, chosen.maxBdt);
      } else {
        statusText = assessment.outcomeText ?? 'Saved';
        amountOrAction = assessment.published ? 'Published' : 'Saved';
      }
    } else {
      statusText = 'Step ${assessment.currentStep} of 7';
      amountOrAction = 'Continue';
    }

    return RecentAssessmentRow(
      deviceLabel: assessment.deviceType.label,
      icon: _iconFor(assessment.deviceType),
      title: assessment.deviceName,
      statusText: statusText,
      amountOrAction: amountOrAction,
      isActionHighlighted: !isCompleted,
      headerColor: isCompleted ? palette.hero : palette.rust,
      onTap: isCompleted
          ? () => context.push('/assessments/${assessment.id}')
          : () => context.go(resumeRouteForAssessment(assessment)),
    );
  }

  Widget _buildSearchResults(
    BuildContext context, {
    required String query,
    required List<Assessment> assessments,
    required List<MarketplaceCase> cases,
    required List<Handler> handlers,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final matchedAssessments = assessments
        .where(
          (a) =>
              a.deviceName.toLowerCase().contains(query) ||
              a.id.toLowerCase().contains(query) ||
              a.pickupArea.toLowerCase().contains(query),
        )
        .toList(growable: false);

    final matchedCases = cases
        .where(
          (c) =>
              c.deviceName.toLowerCase().contains(query) ||
              c.area.toLowerCase().contains(query) ||
              c.id.toLowerCase().contains(query),
        )
        .toList(growable: false);

    final matchedHandlers = handlers
        .where(
          (h) =>
              h.name.toLowerCase().contains(query) ||
              h.specialty.toLowerCase().contains(query) ||
              h.type.label.toLowerCase().contains(query),
        )
        .toList(growable: false);

    if (matchedAssessments.isEmpty &&
        matchedCases.isEmpty &&
        matchedHandlers.isEmpty) {
      return AppCard(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.lg),
            child: Text(
              'No results for "$_query"',
              style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matchedAssessments.isNotEmpty) ...[
          Text('Assessments', style: textTheme.titleMedium),
          const SizedBox(height: Space.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < matchedAssessments.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListRow(
                    title: matchedAssessments[i].deviceName,
                    subtitle:
                        '${matchedAssessments[i].id} · ${matchedAssessments[i].pickupArea}',
                    showChevron: true,
                    onTap: () {
                      final a = matchedAssessments[i];
                      if (a.status == AssessmentStatus.completed) {
                        context.push('/assessments/${a.id}');
                      } else {
                        context.go(resumeRouteForAssessment(a));
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
        ],
        if (matchedCases.isNotEmpty) ...[
          Text('Marketplace', style: textTheme.titleMedium),
          const SizedBox(height: Space.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < matchedCases.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListRow(
                    title: matchedCases[i].deviceName,
                    subtitle:
                        '${matchedCases[i].area} · ${formatTaka(matchedCases[i].expectedBdt)}',
                    showChevron: true,
                    onTap: () => context.go('/marketplace'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
        ],
        if (matchedHandlers.isNotEmpty) ...[
          Text('Handlers', style: textTheme.titleMedium),
          const SizedBox(height: Space.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < matchedHandlers.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListRow(
                    title: matchedHandlers[i].name,
                    subtitle:
                        '${matchedHandlers[i].distanceKm} km · ${matchedHandlers[i].casesDone} cases done',
                    showChevron: true,
                    onTap: () => context.push('/profile/handlers'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DiagnoseHeroCard extends StatelessWidget {
  const _DiagnoseHeroCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(
        color: palette.hero,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Diagnose & assess',
            style: textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: Space.xs),
          Text(
            'Scan, diagnose and get offers in about 3 minutes',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: Space.lg),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: const [
              _StepperPill(step: '1', label: 'Scan'),
              _StepperDot(),
              _StepperPill(step: '2', label: 'Diagnose'),
              _StepperDot(),
              _StepperPill(step: '3', label: 'Get offers'),
            ],
          ),
          const SizedBox(height: Space.lg),
          AppButton.primary(
            label: 'Start assessment',
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _StepperPill extends StatelessWidget {
  const _StepperPill({required this.step, required this.label});

  final String step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.rust,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: textTheme.labelSmall?.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(width: Space.xs),
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}

class _StepperDot extends StatelessWidget {
  const _StepperDot();

  @override
  Widget build(BuildContext context) {
    return Text(
      '·',
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(color: Colors.white.withValues(alpha: 0.6)),
    );
  }
}
