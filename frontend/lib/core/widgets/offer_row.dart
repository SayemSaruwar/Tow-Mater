import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class OfferRow extends StatelessWidget {
  const OfferRow({
    super.key,
    required this.handlerName,
    required this.subtitle,
    required this.amountText,
    this.netText,
    this.rank,
    this.highlighted = false,
    this.onTap,
    this.onHandlerTap,
    this.onInfoTap,
  });

  final String handlerName;
  final String subtitle;
  final String amountText;
  final String? netText;
  final int? rank;
  final bool highlighted;
  final VoidCallback? onTap;
  final VoidCallback? onHandlerTap;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: highlighted ? palette.rustTint : palette.card,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.lg,
            vertical: Space.md,
          ),
          child: Row(
            children: [
              if (rank != null) ...[
                Container(
                  width: Sizes.icon + Space.xs,
                  height: Sizes.icon + Space.xs,
                  decoration: BoxDecoration(
                    color: palette.line.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$rank',
                    style: textTheme.labelSmall?.copyWith(color: palette.ink),
                  ),
                ),
                const SizedBox(width: Space.md),
              ] else ...[
                Icon(Symbols.storefront, size: Sizes.icon, color: palette.rust),
                const SizedBox(width: Space.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onHandlerTap != null)
                      GestureDetector(
                        onTap: onHandlerTap,
                        child: Text(
                          handlerName,
                          style: textTheme.titleSmall?.copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: palette.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    else
                      Text(
                        handlerName,
                        style: textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: Space.xs),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(amountText, style: textTheme.titleSmall),
                  if (netText != null) ...[
                    const SizedBox(height: Space.xs),
                    Text(
                      netText!,
                      style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                    ),
                  ],
                ],
              ),
              if (onInfoTap != null) ...[
                const SizedBox(width: Space.xs),
                IconButton(
                  onPressed: onInfoTap,
                  icon: Icon(
                    Symbols.info,
                    size: Sizes.icon,
                    color: palette.muted,
                  ),
                  tooltip: 'Offer details',
                  visualDensity: VisualDensity.compact,
                ),
              ] else if (onTap != null && rank == null) ...[
                const SizedBox(width: Space.xs),
                Icon(
                  Symbols.chevron_right,
                  size: Sizes.icon,
                  color: palette.muted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
