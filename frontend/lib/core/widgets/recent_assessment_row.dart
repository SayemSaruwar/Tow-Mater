import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class RecentAssessmentRow extends StatelessWidget {
  const RecentAssessmentRow({
    super.key,
    required this.deviceLabel,
    required this.title,
    required this.statusText,
    required this.amountOrAction,
    this.icon = Symbols.smartphone,
    this.headerColor,
    this.isActionHighlighted = false,
    this.onTap,
  });

  final String deviceLabel;
  final String title;
  final String statusText;
  final String amountOrAction;
  final IconData icon;
  final Color? headerColor;
  final bool isActionHighlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(Radii.card);

    return Material(
      color: palette.card,
      elevation: 0,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Space.md),
              color: headerColor ?? palette.rust,
              child: Row(
                children: [
                  Icon(icon, size: Sizes.icon, color: Colors.white),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      deviceLabel,
                      style: textTheme.titleSmall?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    statusText,
                    style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    amountOrAction,
                    style: textTheme.titleSmall?.copyWith(
                      color: isActionHighlighted ? palette.rust : palette.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
