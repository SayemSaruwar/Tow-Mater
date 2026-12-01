import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'simulated_data_badge.dart';

class BestOfferCard extends StatelessWidget {
  const BestOfferCard({
    super.key,
    this.badgeLabel = 'Best overall',
    required this.handlerName,
    required this.amountText,
    required this.subtitle,
    this.metaText,
    this.showSimulatedBadge = true,
    this.primaryLabel = 'Accept',
    this.secondaryLabel = 'Details',
    this.onPrimary,
    this.onSecondary,
    this.onHandlerTap,
  });

  final String badgeLabel;
  final String handlerName;
  final String amountText;
  final String subtitle;
  final String? metaText;
  final bool showSimulatedBadge;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final VoidCallback? onHandlerTap;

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
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.md,
                  vertical: Space.xs,
                ),
                decoration: BoxDecoration(
                  color: palette.ok,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
                child: Text(
                  badgeLabel,
                  style: textTheme.labelSmall?.copyWith(color: Colors.white),
                ),
              ),
              if (showSimulatedBadge) const SimulatedDataBadge(),
            ],
          ),
          const SizedBox(height: Space.md),
          if (onHandlerTap != null)
            GestureDetector(
              onTap: onHandlerTap,
              child: Text(
                handlerName,
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            )
          else
            Text(
              handlerName,
              style: textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
          const SizedBox(height: Space.xs),
          Text(
            amountText,
            style: textTheme.displayLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: Space.xs),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          if (metaText != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              metaText!,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ],
          if (onPrimary != null || onSecondary != null) ...[
            const SizedBox(height: Space.lg),
            Row(
              children: [
                if (onPrimary != null)
                  Expanded(
                    child: AppButton.primary(
                      label: primaryLabel,
                      onPressed: onPrimary,
                    ),
                  ),
                if (onPrimary != null && onSecondary != null)
                  const SizedBox(width: Space.md),
                if (onSecondary != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onSecondary,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        minimumSize: const Size.fromHeight(Sizes.buttonHeight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Radii.button),
                        ),
                        textStyle: textTheme.titleSmall,
                      ),
                      child: Text(secondaryLabel),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
