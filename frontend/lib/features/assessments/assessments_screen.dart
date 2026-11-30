import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/assessment_provider.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final provider = context.watch<AssessmentProvider>();
    final items = provider.assessments;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your recoveries', style: textTheme.headlineLarge),
              const SizedBox(height: Space.lg),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                  itemBuilder: (context, index) {
                    final assessment = items[index];
                    final isCompleted =
                        assessment.status == AssessmentStatus.completed;
                    final verdict = assessment.verdict;
                    VerdictOption? chosenOption;
                    if (verdict != null) {
                      final route = verdict.selectedRoute ??
                          verdict.recommendedOption.routeType;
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
                      } else if (chosenOption != null) {
                        statusText = chosenOption.routeType.label;
                        actionText = formatTakaRange(
                          chosenOption.minBdt,
                          chosenOption.maxBdt,
                        );
                      } else {
                        statusText = assessment.outcomeText ?? 'Saved';
                        actionText = assessment.published ? 'Published' : 'Saved';
                      }
                    } else {
                      statusText = 'Step ${assessment.currentStep} of 7';
                      actionText = 'Continue';
                    }

                    return RecentAssessmentRow(
                      deviceLabel: assessment.deviceType.label,
                      title: assessment.deviceName,
                      statusText: statusText,
                      amountOrAction: actionText,
                      isActionHighlighted: !isCompleted,
                      headerColor:
                          isCompleted ? palette.hero : palette.rust,
                      onTap: !isCompleted
                          ? () {
                              final String route;
                              if (assessment.currentStep >= 3) {
                                route = '/assess/${assessment.id}/scan';
                              } else if (assessment.currentStep >= 2) {
                                route = '/assess/${assessment.id}/questions/b';
                              } else {
                                route = '/assess/${assessment.id}/questions/a';
                              }
                              context.go(route);
                            }
                          : (!assessment.published && assessment.verdict != null
                              ? () => context.go('/assess/${assessment.id}/report')
                              : null),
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
