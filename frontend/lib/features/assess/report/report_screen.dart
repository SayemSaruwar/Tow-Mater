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
import 'publish_sheet.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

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

    if (assessment == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load report.';
      });
      return;
    }

    await provider.completeReport();
    if (!mounted) return;

    setState(() => _isLoading = false);
  }

  String _reportedSummary(Assessment assessment) {
    final byId = {for (final a in assessment.answers) a.questionId: a.value};
    final parts = <String>[];

    final cracks = byId['b_cracks'];
    if (cracks == 'Severe') {
      parts.add('Cracked screen');
    } else if (cracks == 'Hairline') {
      parts.add('Hairline screen cracks');
    }

    final battery = byId['b_battery'];
    if (battery == 'Drains fast') {
      parts.add('Battery drains fast');
    } else if (battery is String && battery != 'Fine') {
      parts.add('Battery: ${battery.toLowerCase()}');
    }

    final charging = byId['b_charging'];
    if (charging == 'Slow') {
      parts.add('Charges slowly');
    } else if (charging is String && charging != 'Normal') {
      parts.add('Charging: ${charging.toLowerCase()}');
    }

    final liquid = byId['b_liquid'];
    if (liquid is String && liquid != 'Never') {
      parts.add('Liquid: ${liquid.toLowerCase()}');
    }

    if (parts.isEmpty) return 'None reported';
    return parts.join(', ');
  }

  Future<void> _saveAndFinish() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final provider = context.read<AssessmentProvider>();
    await provider.completeReport();
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (provider.error != null) {
      AppToast.error(context, provider.error!.message);
      return;
    }

    context.go('/home');
    AppToast.success(context, 'Assessment saved');
  }

  Future<void> _onPublish() async {
    if (_isSubmitting) return;
    final confirmed = await showPublishAssessmentSheet(context);
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    final provider = context.read<AssessmentProvider>();
    await provider.publish();
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (provider.error != null) {
      AppToast.error(context, provider.error!.message);
      return;
    }

    context.go('/assess/${widget.assessmentId}/offers');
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/assess/${widget.assessmentId}/verdict');
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: 'Report',
              currentStep: 7,
              totalSteps: 7,
              onBack: () => context.go('/assess/${widget.assessmentId}/verdict'),
              onClose: _handleClose,
            ),
            Expanded(
              child: _buildBody(context, assessment, palette, textTheme),
            ),
            if (assessment != null && !_isLoading && _loadError == null)
              _buildBottomActions(context, palette, assessment),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    AppPalette palette,
    Assessment assessment,
  ) {
    final isExpired = assessment.isExpired;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bg,
        border: Border(top: BorderSide(color: palette.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.screenMargin,
            vertical: Space.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isExpired) ...[
                Text(
                  'Valuation expired. Refresh to continue.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: palette.bad),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Space.sm),
              ],
              AppButton.primary(
                label: 'Publish assessment',
                isLoading: _isSubmitting,
                onPressed: isExpired ? null : _onPublish,
              ),
              const SizedBox(height: Space.sm),
              AppButton.secondary(
                label: 'Save and finish',
                onPressed: _isSubmitting ? null : _saveAndFinish,
              ),
            ],
          ),
        ),
      ),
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

    if (_loadError != null || assessment == null) {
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
                _loadError ?? 'Could not load report.',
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

    final findings = assessment.findings;
    final observedCount =
        findings.where((f) => f.source == EvidenceSource.observed).length;
    final reportedCount =
        findings.where((f) => f.source == EvidenceSource.youReported).length;
    final uncertainCount =
        findings.where((f) => f.source == EvidenceSource.uncertain).length;

    final verdict = assessment.verdict;
    VerdictOption? chosenOption;
    if (verdict != null) {
      final route = verdict.selectedRoute ?? verdict.recommendedOption.routeType;
      chosenOption = verdict.options.firstWhere(
        (o) => o.routeType == route,
        orElse: () => verdict.recommendedOption,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Evidence report', style: textTheme.headlineMedium),
          const SizedBox(height: Space.xs),
          Text(
            'Every finding, with its source',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.sm),
          const SimulatedDataBadge(),
          const SizedBox(height: Space.lg),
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
                const SizedBox(height: Space.sm),
                Text(
                  'Reported: ${_reportedSummary(assessment)}',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: _CountCell(
                    source: EvidenceSource.observed,
                    count: observedCount,
                  ),
                ),
                Expanded(
                  child: _CountCell(
                    source: EvidenceSource.youReported,
                    count: reportedCount,
                  ),
                ),
                Expanded(
                  child: _CountCell(
                    source: EvidenceSource.uncertain,
                    count: uncertainCount,
                  ),
                ),
              ],
            ),
          ),
          if (chosenOption != null) ...[
            const SizedBox(height: Space.md),
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chosen route',
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          chosenOption.routeType.label,
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Text(
                    formatTakaRange(chosenOption.minBdt, chosenOption.maxBdt),
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Space.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Findings', style: textTheme.titleLarge),
              Text(
                'Confidence',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < findings.length; i++) ...[
                  if (i > 0) const Divider(),
                  _ReportFindingRow(finding: findings[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountCell extends StatelessWidget {
  const _CountCell({
    required this.source,
    required this.count,
  });

  final EvidenceSource source;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$count', style: textTheme.titleLarge),
        const SizedBox(height: Space.xs),
        EvidenceLabel(source: source),
      ],
    );
  }
}

class _ReportFindingRow extends StatelessWidget {
  const _ReportFindingRow({required this.finding});

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isUserReported = finding.source == EvidenceSource.youReported ||
        finding.confidence == null;
    final confidenceText = isUserReported
        ? 'n/a'
        : '${(finding.confidence! * 100).round()}%';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        children: [
          StatusCircle(status: finding.status),
          const SizedBox(width: Space.md),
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
                    Text(finding.label, style: textTheme.titleSmall),
                    EvidenceLabel(source: finding.source),
                  ],
                ),
                const SizedBox(height: Space.xs),
                Text(
                  finding.title,
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Text(
            confidenceText,
            style: textTheme.titleSmall?.copyWith(
              color: isUserReported ? palette.muted : palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
