import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../../../data/seed/seed_data.dart';

class AssessingScreen extends StatefulWidget {
  const AssessingScreen({
    super.key,
    required this.assessmentId,
    this.isRefresh = false,
  });

  final String assessmentId;
  final bool isRefresh;

  @override
  State<AssessingScreen> createState() => _AssessingScreenState();
}

class _AssessingScreenState extends State<AssessingScreen> {
  bool _hasStarted = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted || _hasStarted) return;
    _hasStarted = true;

    final provider = context.read<AssessmentProvider>();
    await provider.loadById(widget.assessmentId);
    if (!mounted) return;

    await provider.runAssessment();
    if (!mounted || _hasNavigated) return;

    if (provider.error == null) {
      _hasNavigated = true;
      context.go(
        widget.isRefresh
            ? '/assess/${widget.assessmentId}/verdict'
            : '/assess/${widget.assessmentId}/diagnosis',
      );
    }
  }

  void _retry() {
    _hasStarted = false;
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<AssessmentProvider>();
    final assessment = provider.active;
    final currentStep = provider.processingStep;
    final error = provider.error;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          children: [
            const FlowHeader(
              title: 'Assessing',
              currentStep: 4,
              totalSteps: 7,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Space.screenMargin),
                child: error != null
                    ? _buildErrorState(context, error.message)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Assessing', style: textTheme.headlineMedium),
                          const SizedBox(height: Space.xs),
                          Text(
                            assessment?.deviceName ??
                                SeedData.demoAssessment.deviceName,
                            style: textTheme.bodyLarge?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                          const SizedBox(height: Space.xl),
                          AppCard(
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < SeedData.processingSteps.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(height: Space.lg),
                                  _ChecklistRow(
                                    label: SeedData.processingSteps[i],
                                    state: _rowState(i, currentStep),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StepRowState _rowState(int index, int completedCount) {
    if (index < completedCount) return _StepRowState.done;
    if (index == completedCount) return _StepRowState.inProgress;
    return _StepRowState.pending;
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Center(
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
            'Something went wrong',
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.xs),
          Text(
            message == 'Something went wrong'
                ? 'Please check your connection and try again.'
                : message,
            style: textTheme.bodyMedium?.copyWith(color: palette.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.xl),
          AppButton.secondary(
            label: 'Retry',
            expand: false,
            onPressed: _retry,
          ),
        ],
      ),
    );
  }
}

enum _StepRowState { pending, inProgress, done }

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.label,
    required this.state,
  });

  final String label;
  final _StepRowState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    Widget leading;
    Color textColor;

    switch (state) {
      case _StepRowState.done:
        leading = const StatusCircle(status: FindingStatus.ok);
        textColor = palette.ink;
        break;
      case _StepRowState.inProgress:
        leading = SizedBox(
          width: 24,
          height: 24,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: palette.rust,
            ),
          ),
        );
        textColor = palette.ink;
        break;
      case _StepRowState.pending:
        leading = Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.line, width: 1.5),
          ),
        );
        textColor = palette.muted;
        break;
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: state == _StepRowState.pending ? 0.65 : 1.0,
      child: Row(
        children: [
          leading,
          const SizedBox(width: Space.md),
          Expanded(
            child: Text(
              label,
              style: textTheme.titleSmall?.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
