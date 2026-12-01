import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'top_inset.dart';

class FlowHeader extends StatelessWidget {
  const FlowHeader({
    super.key,
    required this.title,
    required this.currentStep,
    this.totalSteps = 7,
    this.onBack,
    this.onClose,
  });

  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final progress = totalSteps > 0
        ? (currentStep / totalSteps).clamp(0.0, 1.0)
        : 0.0;

    return TopSafe(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xs,
            ),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    onPressed: onBack,
                    icon: Icon(
                      Symbols.chevron_left,
                      size: Sizes.icon,
                      color: palette.ink,
                    ),
                    tooltip: 'Back',
                  )
                else
                  const SizedBox(width: Space.xl * 2),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'Step $currentStep of $totalSteps',
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
                if (onClose != null)
                  IconButton(
                    onPressed: onClose,
                    icon: Icon(
                      Symbols.close,
                      size: Sizes.icon,
                      color: palette.ink,
                    ),
                    tooltip: 'Close',
                  )
                else
                  const SizedBox(width: Space.sm),
              ],
            ),
          ),
          LinearProgressIndicator(
            value: progress,
            minHeight: Space.xs / 2,
            backgroundColor: palette.line,
            valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
          ),
        ],
      ),
    );
  }
}
