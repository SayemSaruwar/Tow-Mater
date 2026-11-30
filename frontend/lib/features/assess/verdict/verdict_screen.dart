import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../new_assessment/leave_assessment_sheet.dart';

class VerdictScreen extends StatefulWidget {
  const VerdictScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<VerdictScreen> createState() => _VerdictScreenState();
}

class _VerdictScreenState extends State<VerdictScreen> {
  bool _isLoading = true;
  String? _loadError;
  bool _whyExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final provider = context.read<AssessmentProvider>();
    final assessment = await provider.loadById(widget.assessmentId);
    if (!mounted) return;

    if (assessment == null || assessment.verdict == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load verdict.';
      });
      return;
    }

    setState(() => _isLoading = false);
  }

  Future<void> _handleClose() async {
    final saveDraft = await showLeaveAssessmentSheet(context);
    if (saveDraft && mounted) {
      context.go('/assessments');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final assessment = context.watch<AssessmentProvider>().active;
    final verdict = assessment?.verdict;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/assess/${widget.assessmentId}/diagnosis');
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: 'Verdict',
              currentStep: 6,
              totalSteps: 7,
              onBack: () =>
                  context.go('/assess/${widget.assessmentId}/diagnosis'),
              onClose: _handleClose,
            ),
            Expanded(
              child: _buildBody(
                context,
                assessment: assessment,
                verdict: verdict,
                palette: palette,
                textTheme: textTheme,
              ),
            ),
            BottomActionBar(
              primaryLabel: 'Build evidence report',
              onPrimary: assessment != null &&
                      verdict != null &&
                      !_isLoading &&
                      _loadError == null
                  ? () => context.go('/assess/${widget.assessmentId}/report')
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required Assessment? assessment,
    required Verdict? verdict,
    required AppPalette palette,
    required TextTheme textTheme,
  }) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null || assessment == null || verdict == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.error_outline,
                size: Sizes.icon * 1.5,
                color: palette.bad,
              ),
              const SizedBox(height: Space.md),
              Text(
                _loadError ?? 'Could not load verdict.',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.lg),
              AppButton.secondary(
                label: 'Retry',
                expand: false,
                onPressed: _init,
              ),
            ],
          ),
        ),
      );
    }

    final recommended = verdict.recommendedOption;
    final selectedRoute = verdict.selectedRoute ?? recommended.routeType;
    final activeOption = verdict.options.firstWhere(
      (o) => o.routeType == selectedRoute,
      orElse: () => recommended,
    );
    final isRecommendedActive = activeOption.routeType == recommended.routeType;
    final otherOptions = verdict.options
        .where((o) => o.routeType != activeOption.routeType)
        .toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${assessment.deviceName} · ${assessment.pickupArea}',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.sm),
          const SimulatedDataBadge(),
          const SizedBox(height: Space.lg),
          HeroCard(
            badgeLabel: isRecommendedActive ? 'Recommended' : 'Your choice',
            badgeColor: isRecommendedActive ? palette.ok : palette.rust,
            title: activeOption.routeType.label,
            value: formatTakaRange(activeOption.minBdt, activeOption.maxBdt),
            caption: activeOption.description,
            confidenceLabel:
                'Confidence ${(activeOption.confidence * 100).round()}%',
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  children: [
                    EvidenceLabel(source: EvidenceSource.modelEstimate),
                    EvidenceLabel(source: EvidenceSource.marketReference),
                  ],
                ),
                if (activeOption.routeType != RouteType.scrap) ...[
                  const SizedBox(height: Space.md),
                  Text(
                    verdict.uncertaintyNote,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (activeOption.routeType == RouteType.scrap &&
              activeOption.parts.isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What still works?', style: textTheme.titleMedium),
                  const SizedBox(height: Space.md),
                  for (var i = 0; i < activeOption.parts.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListRow(
                      title: activeOption.parts[i].name,
                      trailingText: formatTakaRange(
                        activeOption.parts[i].minBdt,
                        activeOption.parts[i].maxBdt,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: Space.sm),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: Space.xl),
          Text('Other options', style: textTheme.titleLarge),
          const SizedBox(height: Space.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < otherOptions.length; i++) ...[
                  if (i > 0) const Divider(),
                  _OptionRow(
                    option: otherOptions[i],
                    onTap: () => context
                        .read<AssessmentProvider>()
                        .chooseRoute(otherOptions[i].routeType),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => setState(() => _whyExpanded = !_whyExpanded),
                  borderRadius: BorderRadius.circular(Radii.card),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Why this verdict',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Icon(
                        _whyExpanded
                            ? Symbols.expand_less
                            : Symbols.expand_more,
                        size: Sizes.icon,
                        color: palette.muted,
                      ),
                    ],
                  ),
                ),
                if (_whyExpanded) ...[
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Text(
                        'Condition score ${verdict.conditionScore}',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(width: Space.sm),
                      const EvidenceLabel(source: EvidenceSource.modelEstimate),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    verdict.conditionSummary,
                    style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                  ),
                  if (verdict.recommendedExplanation.isNotEmpty) ...[
                    const SizedBox(height: Space.sm),
                    Text(
                      verdict.recommendedExplanation,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.onTap,
  });

  final VerdictOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(option.routeType.label, style: textTheme.titleSmall),
                      if (option.recommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.sm,
                            vertical: Space.xs / 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.ok.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Text(
                            'Recommended',
                            style: textTheme.labelSmall
                                ?.copyWith(color: palette.ok),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    option.description,
                    style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatTakaRange(option.minBdt, option.maxBdt),
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: Space.xs),
                Text(
                  '${(option.confidence * 100).round()}%',
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
