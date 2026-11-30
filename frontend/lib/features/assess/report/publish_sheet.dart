import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';

/// Confirmation sheet for publishing an assessment to verified handlers.
/// Returns `true` if the user confirms publishing.
Future<bool> showPublishAssessmentSheet(BuildContext context) async {
  final result = await AppBottomSheet.show<bool>(
    context: context,
    title: 'Share with verified handlers',
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Handlers see device facts and evidence. Your address, phone and IMEI stay hidden.',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.xl),
          AppButton.primary(
            label: 'Publish assessment',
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

  return result ?? false;
}
