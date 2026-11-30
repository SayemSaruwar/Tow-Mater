import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';

/// Confirmation sheet shown when the user tries to leave the assessment flow.
/// Returns `true` if the user chooses "Save as draft", or `false` / `null`
/// if they choose "Keep editing".
Future<bool> showLeaveAssessmentSheet(BuildContext context) async {
  final result = await AppBottomSheet.show<bool>(
    context: context,
    title: 'Leave assessment?',
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your progress will be saved as a draft so you can continue later.',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.xl),
          AppButton.primary(
            label: 'Keep editing',
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
          const SizedBox(height: Space.md),
          AppButton.secondary(
            label: 'Save as draft',
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
