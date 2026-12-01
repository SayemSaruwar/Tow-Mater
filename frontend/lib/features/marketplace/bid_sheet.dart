import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/marketplace_provider.dart';

Future<void> showMarketplaceBidSheet(
  BuildContext context,
  MarketplaceCase item,
) {
  return AppBottomSheet.show<void>(
    context: context,
    title: item.deviceName,
    builder: (sheetContext) => _BidSheetContent(item: item),
  );
}

class _BidSheetContent extends StatefulWidget {
  const _BidSheetContent({required this.item});

  final MarketplaceCase item;

  @override
  State<_BidSheetContent> createState() => _BidSheetContentState();
}

class _BidSheetContentState extends State<_BidSheetContent> {
  final TextEditingController _controller = TextEditingController();
  String? _validationError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed <= 0) {
      setState(() {
        _validationError = 'Enter a positive whole number in ৳.';
      });
      return;
    }

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    final provider = context.read<MarketplaceProvider>();
    final ok = await provider.submitBid(widget.item.id, parsed);
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      if (!ok) {
        _validationError = provider.error?.message ?? 'Could not submit offer.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<MarketplaceProvider>();
    final submittedAmount = provider.submittedBidFor(widget.item.id);
    final item = widget.item;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${item.id} · ${item.condition} condition · ${item.area} · ${item.distanceKm} km',
          style: textTheme.bodyMedium?.copyWith(color: palette.muted),
        ),
        const SizedBox(height: Space.xs),
        Text(
          'Expected recovery ${formatTaka(item.expectedBdt)}',
          style: textTheme.titleSmall,
        ),
        const SizedBox(height: Space.lg),
        if (submittedAmount != null) ...[
          AppCard(
            color: palette.ok.withValues(alpha: 0.12),
            child: Row(
              children: [
                const StatusCircle(status: FindingStatus.ok),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    'Offer of ${formatTaka(submittedAmount)} submitted',
                    style: textTheme.titleSmall?.copyWith(color: palette.ok),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),
          AppButton.secondary(
            label: 'Back',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ] else ...[
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Your offer in ৳',
              hintText: 'e.g. 17000',
              errorText: _validationError,
              fillColor: palette.bg,
            ),
          ),
          const SizedBox(height: Space.xl),
          AppButton.primary(
            label: 'Submit offer',
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
          const SizedBox(height: Space.md),
          AppButton.secondary(
            label: 'Back',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ],
    );
  }
}
