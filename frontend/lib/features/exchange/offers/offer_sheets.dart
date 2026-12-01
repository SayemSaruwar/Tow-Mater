import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';

/// Opens the offer detail sheet for [offer] and returns `true` if the user
/// taps "Accept this offer".
Future<bool> showOfferDetailSheet(
  BuildContext context, {
  required Offer offer,
  required Handler handler,
}) async {
  final String title;
  final String body;

  switch (offer.kind) {
    case OfferKind.repairQuote:
      title = 'Repair quote: ${formatTaka(offer.amountBdt)}';
      body =
          'Expected net ${formatTaka(offer.netToUserBdt)} after resale. '
          'The repair partner confirms the price after a physical check.';
    case OfferKind.buyAsIs:
      title = 'Buy offer';
      body = 'Paid on handover. A physical check can change the final price.';
    case OfferKind.scrap:
      title = 'Scrap offer';
      body = 'Formal material recovery with a recovery record.';
  }

  final accepted = await AppBottomSheet.show<bool>(
    context: context,
    title: title,
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${handler.name} · ${handler.distanceKm} km · '
            '${handler.casesDone} cases done',
            style: textTheme.bodyMedium?.copyWith(color: palette.muted),
          ),
          if (offer.kind != OfferKind.repairQuote) ...[
            const SizedBox(height: Space.sm),
            Text(
              '${formatTaka(offer.amountBdt)} · '
              'Expected net ${formatTaka(offer.netToUserBdt)}',
              style: textTheme.titleSmall,
            ),
          ],
          const SizedBox(height: Space.md),
          Text(
            body,
            style: textTheme.bodyLarge?.copyWith(color: palette.ink),
          ),
          const SizedBox(height: Space.xl),
          AppButton.primary(
            label: 'Accept this offer',
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
          const SizedBox(height: Space.md),
          AppButton.secondary(
            label: 'Back',
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
        ],
      );
    },
  );

  return accepted ?? false;
}

/// Opens the handler details sheet using the seeded [handler] data.
Future<void> showHandlerSheet(
  BuildContext context, {
  required Handler handler,
}) {
  return AppBottomSheet.show<void>(
    context: context,
    title: handler.name,
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (handler.verified) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.md,
                    vertical: Space.xs,
                  ),
                  decoration: BoxDecoration(
                    color: palette.ok.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.verified,
                        size: Sizes.icon,
                        color: palette.ok,
                      ),
                      const SizedBox(width: Space.xs),
                      Text(
                        'Verified',
                        style: textTheme.labelSmall?.copyWith(color: palette.ok),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Space.md),
              ],
              Text(
                '${handler.distanceKm} km away',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
          const SizedBox(height: Space.lg),
          _HandlerDetailRow(
            label: 'Specialty: ${handler.specialty}',
          ),
          const SizedBox(height: Space.sm),
          _HandlerDetailRow(
            label: 'Turnaround: ${handler.turnaround}',
          ),
          const SizedBox(height: Space.sm),
          _HandlerDetailRow(
            label: 'Cases completed: ${handler.casesDone}',
          ),
          const SizedBox(height: Space.xl),
          AppButton.secondary(
            label: 'Close',
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      );
    },
  );
}

class _HandlerDetailRow extends StatelessWidget {
  const _HandlerDetailRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}

/// Opens the confirmation sheet for keeping the device instead of accepting an
/// offer. Returns `true` if the user confirms "Keep device".
Future<bool> showKeepDeviceSheet(BuildContext context) async {
  final confirmed = await AppBottomSheet.show<bool>(
    context: context,
    title: 'Keep your device?',
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'The assessment closes without a handover. Your valuation stays on file.',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.xl),
          AppButton.primary(
            label: 'Keep device',
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
          const SizedBox(height: Space.md),
          AppButton.secondary(
            label: 'Back',
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
