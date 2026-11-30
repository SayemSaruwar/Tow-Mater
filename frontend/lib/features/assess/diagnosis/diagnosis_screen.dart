import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../new_assessment/leave_assessment_sheet.dart';
import 'diagnosis_model_picker_sheet.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  bool _isLoading = true;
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
        _loadError = 'Could not load assessment.';
      });
      return;
    }

    setState(() => _isLoading = false);
  }

  Finding _effectiveFinding(Finding finding, Assessment assessment) {
    if (finding.id == 'f_model' &&
        assessment.labelMatchChoice == 'user' &&
        finding.source != EvidenceSource.youReported) {
      String? userModel;
      for (final ans in assessment.answers) {
        if (ans.questionId == 'a_model' && ans.value is String) {
          userModel = ans.value as String;
          break;
        }
      }
      return finding.copyWith(
        title: userModel ?? assessment.deviceName,
        detailNote: 'Your choice, selected by you',
        status: FindingStatus.reported,
        source: EvidenceSource.youReported,
      );
    }
    return finding;
  }

  Future<void> _onTapFinding(Finding finding, Assessment assessment) async {
    if (finding.id == 'f_model') {
      final wantsChange = await showWhyWeThinkSoSheet(context);
      if (wantsChange != true || !mounted) return;

      final picked = await showDiagnosisModelPickerSheet(
        context: context,
        currentModel: finding.title,
      );
      if (picked == null || !mounted) return;

      await context.read<AssessmentProvider>().chooseModel(
            modelName: picked.name,
            modelNumber: picked.modelNumber,
          );
      return;
    }

    await AppBottomSheet.show<void>(
      context: context,
      title: finding.label,
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        final textTheme = Theme.of(sheetContext).textTheme;
        final notes = (finding.detailNote ?? '').split('\n');

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EvidenceLabel(source: finding.source),
            const SizedBox(height: Space.md),
            Text(finding.title, style: textTheme.titleMedium),
            for (final line in notes)
              if (line.trim().isNotEmpty) ...[
                const SizedBox(height: Space.sm),
                Text(
                  line,
                  style: textTheme.bodyLarge?.copyWith(color: palette.muted),
                ),
              ],
          ],
        );
      },
    );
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
        if (!didPop) _handleClose();
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: 'Diagnosis',
              currentStep: 5,
              totalSteps: 7,
              onClose: _handleClose,
            ),
            Expanded(
              child: _buildBody(context, assessment, palette, textTheme),
            ),
            BottomActionBar(
              primaryLabel: 'See the verdict',
              onPrimary: assessment != null && !_isLoading && _loadError == null
                  ? () => context.go('/assess/${widget.assessmentId}/verdict')
                  : null,
            ),
          ],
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
                _loadError ?? 'Could not load assessment.',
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

    final findings = assessment.findings
        .map((f) => _effectiveFinding(f, assessment))
        .toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${assessment.deviceName} · Assessment ${assessment.id}',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.xl),
          Text('Evidence', style: textTheme.titleLarge),
          const SizedBox(height: Space.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < findings.length; i++) ...[
                  if (i > 0) const Divider(),
                  _FindingRow(
                    finding: findings[i],
                    onTap: () => _onTapFinding(findings[i], assessment),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  const _FindingRow({
    required this.finding,
    required this.onTap,
  });

  final Finding finding;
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
            StatusCircle(status: finding.status),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    finding.label,
                    style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                  ),
                  const SizedBox(height: Space.xs / 2),
                  Text(
                    finding.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            EvidenceLabel(source: finding.source),
          ],
        ),
      ),
    );
  }
}
