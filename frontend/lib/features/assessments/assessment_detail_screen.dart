import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/assessment_provider.dart';

/// Read-only detail view for a finished assessment (`/assessments/:id`).
/// Displays Diagnosis, Verdict, and Report summary with no editing or flow buttons.
class AssessmentDetailScreen extends StatefulWidget {
  const AssessmentDetailScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<AssessmentDetailScreen> createState() => _AssessmentDetailScreenState();
}

class _AssessmentDetailScreenState extends State<AssessmentDetailScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final found =
        await context.read<AssessmentProvider>().loadById(widget.assessmentId);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _error = found == null ? 'Assessment not found.' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final assessment = context.watch<AssessmentProvider>().byId(widget.assessmentId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/assessments');
            }
          },
          icon: Icon(Symbols.chevron_left, size: Sizes.icon, color: palette.ink),
          tooltip: 'Back',
        ),
        title: Text(widget.assessmentId),
      ),
      body: _buildBody(context, assessment, palette, textTheme),
    );
  }

  Widget _buildBody(
    BuildContext context,
    Assessment? assessment,
    AppPalette palette,
    TextTheme textTheme,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null || assessment == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? 'Assessment not found.', style: textTheme.bodyLarge),
              const SizedBox(height: Space.md),
              AppButton.secondary(
                label: 'Retry',
                expand: false,
                onPressed: _load,
              ),
            ],
          ),
        ),
      );
    }

    final verdict = assessment.verdict;
    VerdictOption? chosenOption;
    if (verdict != null) {
      final route = verdict.selectedRoute ?? verdict.recommendedOption.routeType;
      chosenOption = verdict.options.firstWhere(
        (o) => o.routeType == route,
        orElse: () => verdict.recommendedOption,
      );
    }

    final findings = assessment.findings;
    final observedCount =
        findings.where((f) => f.source == EvidenceSource.observed).length;
    final reportedCount =
        findings.where((f) => f.source == EvidenceSource.youReported).length;
    final uncertainCount =
        findings.where((f) => f.source == EvidenceSource.uncertain).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tow-Mater report ${assessment.id}-EV',
                  style: textTheme.labelLarge?.copyWith(color: palette.rust),
                ),
                const SizedBox(height: Space.xs),
                Text(assessment.deviceName, style: textTheme.titleLarge),
                const SizedBox(height: Space.xs),
                Text(
                  '${assessment.pickupArea} · ${assessment.photoCount} photos',
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
                if (assessment.outcomeText != null) ...[
                  const SizedBox(height: Space.sm),
                  Text(assessment.outcomeText!, style: textTheme.titleSmall),
                ],
                if (assessment.recoveredBdt != null) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    formatTaka(assessment.recoveredBdt!),
                    style: textTheme.titleLarge?.copyWith(color: palette.ok),
                  ),
                ],
              ],
            ),
          ),
          if (chosenOption != null && verdict != null) ...[
            const SizedBox(height: Space.xl),
            Text('Verdict', style: textTheme.titleLarge),
            const SizedBox(height: Space.sm),
            const SimulatedDataBadge(),
            const SizedBox(height: Space.md),
            HeroCard(
              badgeLabel: chosenOption.recommended ? 'Recommended' : 'Chosen',
              badgeColor: chosenOption.recommended ? palette.ok : palette.rust,
              title: chosenOption.routeType.label,
              value: formatTakaRange(chosenOption.minBdt, chosenOption.maxBdt),
              caption: chosenOption.description,
              confidenceLabel:
                  'Confidence ${(chosenOption.confidence * 100).round()}%',
              footer: Text(
                verdict.conditionSummary,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
          if (findings.isNotEmpty) ...[
            const SizedBox(height: Space.xl),
            Text('Diagnosis & Report', style: textTheme.titleLarge),
            const SizedBox(height: Space.sm),
            AppCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ReadOnlyCount(
                    label: observedCount,
                    source: EvidenceSource.observed,
                  ),
                  _ReadOnlyCount(
                    label: reportedCount,
                    source: EvidenceSource.youReported,
                  ),
                  _ReadOnlyCount(
                    label: uncertainCount,
                    source: EvidenceSource.uncertain,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < findings.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListRow(
                      leading: StatusCircle(status: findings[i].status),
                      title: findings[i].label,
                      subtitle: findings[i].title,
                      trailing: EvidenceLabel(source: findings[i].source),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadOnlyCount extends StatelessWidget {
  const _ReadOnlyCount({
    required this.label,
    required this.source,
  });

  final int label;
  final EvidenceSource source;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.xs),
        EvidenceLabel(source: source),
      ],
    );
  }
}
