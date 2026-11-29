import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.title,
    required this.value,
    this.caption,
    this.badgeLabel,
    this.badgeColor,
    this.confidenceLabel,
    this.footer,
  });

  final String title;
  final String value;
  final String? caption;
  final String? badgeLabel;
  final Color? badgeColor;
  final String? confidenceLabel;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(
        color: palette.hero,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (badgeLabel != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.xs,
              ),
              decoration: BoxDecoration(
                color: badgeColor ?? palette.ok,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                badgeLabel!,
                style: textTheme.labelSmall?.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: Space.md),
          ],
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(
            value,
            style: textTheme.displayLarge?.copyWith(color: Colors.white),
          ),
          if (caption != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              caption!,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
          if (confidenceLabel != null) ...[
            const SizedBox(height: Space.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Symbols.check,
                  size: Space.lg,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
                const SizedBox(width: Space.xs),
                Text(
                  confidenceLabel!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: Space.md),
            footer!,
          ],
        ],
      ),
    );
  }
}
