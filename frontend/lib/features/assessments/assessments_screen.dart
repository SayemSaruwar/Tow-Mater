import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/assessment_provider.dart';
import 'assessment_resume.dart';

enum _AssessmentFilter { all, inProgress, completed }

class AssessmentsScreen extends StatefulWidget {
  const AssessmentsScreen({super.key});

  @override
  State<AssessmentsScreen> createState() => _AssessmentsScreenState();
}

class _AssessmentsScreenState extends State<AssessmentsScreen> {
  _AssessmentFilter _filter = _AssessmentFilter.all;

  String _shortDeviceName(String name) {
    if (name.contains('Galaxy ')) {
      return name.split('Galaxy ').last;
    }
    return name;
  }

  Future<bool> _confirmDelete(BuildContext context, Assessment assessment) async {
    final confirmed = await AppBottomSheet.show<bool>(
      context: context,
      title: 'Delete draft?',
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        final textTheme = Theme.of(sheetContext).textTheme;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Remove ${assessment.id} (${assessment.deviceName}) from your drafts?',
              style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: Space.xl),
            AppButton.primary(
              label: 'Delete',
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: Space.md),
            AppButton.secondary(
              label: 'Cancel',
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<AssessmentProvider>().delete(assessment.id);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final provider = context.watch<AssessmentProvider>();

    final filtered = provider.assessments.where((a) {
      switch (_filter) {
        case _AssessmentFilter.all:
          return true;
        case _AssessmentFilter.inProgress:
          return a.status != AssessmentStatus.completed;
        case _AssessmentFilter.completed:
          return a.status == AssessmentStatus.completed;
      }
    }).toList(growable: false);

    return Scaffold(
      body: TopSafe(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Assessments', style: textTheme.headlineLarge),
              const SizedBox(height: Space.xs),
              Text(
                'Your recoveries',
                style: textTheme.bodyLarge?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.lg),
              AppSegmented<_AssessmentFilter>(
                value: _filter,
                onChanged: (value) => setState(() => _filter = value),
                segments: const [
                  AppSegment(value: _AssessmentFilter.all, label: 'All'),
                  AppSegment(
                    value: _AssessmentFilter.inProgress,
                    label: 'In progress',
                  ),
                  AppSegment(
                    value: _AssessmentFilter.completed,
                    label: 'Completed',
                  ),
                ],
              ),
              const SizedBox(height: Space.lg),
              Expanded(
                child: _buildList(context, provider, filtered),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AssessmentProvider provider,
    List<Assessment> items,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.error!.message, style: textTheme.bodyLarge),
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

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No assessments yet',
              style: textTheme.titleMedium?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: Space.lg),
            AppButton.primary(
              label: 'Start assessment',
              expand: false,
              onPressed: () => context.go('/assess/new'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.md),
      itemBuilder: (context, index) {
        final assessment = items[index];
        final isCompleted = assessment.status == AssessmentStatus.completed;
        final verdict = assessment.verdict;
        VerdictOption? chosenOption;
        if (verdict != null) {
          final route =
              verdict.selectedRoute ?? verdict.recommendedOption.routeType;
          chosenOption = verdict.options.firstWhere(
            (o) => o.routeType == route,
            orElse: () => verdict.recommendedOption,
          );
        }

        final String statusText;
        final String actionText;
        if (isCompleted) {
          if (assessment.recoveredBdt != null) {
            statusText = assessment.outcomeText ?? 'Completed';
            actionText = formatTaka(assessment.recoveredBdt!);
          } else {
            final baseStatus = chosenOption != null
                ? chosenOption.routeType.label
                : (assessment.outcomeText ?? 'Saved');
            final validitySuffix = assessment.validUntil != null
                ? (assessment.isExpired
                    ? ' · Valuation expired'
                    : ' · Valuation valid until ${formatShortDate(assessment.validUntil!)}')
                : '';
            statusText = assessment.closedWithoutHandover
                ? 'Closed · $baseStatus$validitySuffix'
                : '$baseStatus$validitySuffix';
            actionText = chosenOption != null
                ? formatTakaRange(chosenOption.minBdt, chosenOption.maxBdt)
                : (assessment.published ? 'Published' : 'Saved');
          }
        } else {
          statusText =
              '${assessment.id} · ${_shortDeviceName(assessment.deviceName)}, Step ${assessment.currentStep} of 7';
          actionText = 'Continue';
        }

        final card = RecentAssessmentRow(
          deviceLabel: assessment.closedWithoutHandover
              ? '${assessment.deviceType.label} · Closed'
              : assessment.deviceType.label,
          title: assessment.deviceName,
          statusText: statusText,
          amountOrAction: actionText,
          isActionHighlighted: !isCompleted,
          headerColor: isCompleted ? palette.hero : palette.rust,
          onTap: isCompleted
              ? () => context.push('/assessments/${assessment.id}')
              : () => context.go(resumeRouteForAssessment(assessment)),
        );

        if (isCompleted) return card;

        return Stack(
          children: [
            Dismissible(
              key: ValueKey('draft_${assessment.id}'),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmDelete(context, assessment),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: Space.xl),
                decoration: BoxDecoration(
                  color: palette.bad,
                  borderRadius: BorderRadius.circular(Radii.card),
                ),
                child: const Icon(Symbols.delete, color: Colors.white),
              ),
              child: card,
            ),
            Positioned(
              top: Space.xs,
              right: Space.xs,
              child: IconButton(
                onPressed: () => _confirmDelete(context, assessment),
                icon: const Icon(
                  Symbols.delete_outline,
                  size: 20,
                  color: Colors.white,
                ),
                tooltip: 'Delete draft',
              ),
            ),
          ],
        );
      },
    );
  }
}
