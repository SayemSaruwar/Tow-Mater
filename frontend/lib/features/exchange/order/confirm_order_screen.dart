import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../../../data/providers/handler_provider.dart';
import '../../../data/providers/offer_provider.dart';
import '../../../data/providers/order_provider.dart';
import '../../../data/seed/seed_data.dart';
import 'exchange_header.dart';

class ConfirmOrderScreen extends StatefulWidget {
  const ConfirmOrderScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  String _selectedWindow = SeedData.pickupWindows.first;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final orderProvider = context.read<OrderProvider>();
      if (orderProvider.order == null && !orderProvider.isLoading) {
        orderProvider.load();
      }
      context.read<AssessmentProvider>().loadById(widget.assessmentId);
    });
  }

  String _offerLine(Offer offer) {
    final amount = formatTaka(offer.amountBdt);
    return switch (offer.kind) {
      OfferKind.repairQuote => 'Repair quote $amount',
      OfferKind.buyAsIs => 'Buy offer $amount',
      OfferKind.scrap => 'Scrap offer $amount',
    };
  }

  String _expectedNetLine(Offer offer) {
    final net = formatTaka(offer.netToUserBdt);
    return offer.kind == OfferKind.repairQuote
        ? 'Expected net after resale $net'
        : 'Expected net $net';
  }

  Future<void> _confirm({
    required Handler handler,
    required Offer offer,
  }) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final orderProvider = context.read<OrderProvider>();
    await orderProvider.createFromOffer(
      handler: handler,
      offer: offer,
      pickupWindow: _selectedWindow,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (orderProvider.error != null) {
      AppToast.error(context, orderProvider.error!.message);
      return;
    }

    final created = orderProvider.order;
    context.go('/orders/${created?.id ?? widget.assessmentId}');
  }

  Handler _resolveHandler(HandlerProvider provider, String handlerId) {
    return provider.byId(handlerId) ??
        SeedData.handlers.firstWhere(
          (h) => h.id == handlerId,
          orElse: () => SeedData.handlers.first,
        );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final orderProvider = context.watch<OrderProvider>();
    final offerProvider = context.watch<OfferProvider>();
    final handlerProvider = context.watch<HandlerProvider>();
    final assessment = context.watch<AssessmentProvider>().active;

    final existingOrder = orderProvider.order;
    final acceptedOffer = offerProvider.accepted ?? existingOrder?.offer;
    final handler = acceptedOffer != null
        ? (existingOrder != null &&
                  existingOrder.offer.handlerId == acceptedOffer.handlerId
              ? existingOrder.handler
              : _resolveHandler(handlerProvider, acceptedOffer.handlerId))
        : null;
    final displayOrderId = existingOrder?.id ?? widget.assessmentId;

    return Scaffold(
      body: Column(
        children: [
          ExchangeHeader(
            title: 'Confirm transaction',
            onBack: () => context.go('/assess/${widget.assessmentId}/offers'),
          ),
          Expanded(
            child: orderProvider.isLoading && acceptedOffer == null
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
                    ),
                  )
                : acceptedOffer == null || handler == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(Space.screenMargin),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                orderProvider.error?.message ??
                                    'No active offer selected.',
                                style: textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: Space.lg),
                              AppButton.primary(
                                label: 'Retry',
                                expand: false,
                                onPressed: () => orderProvider.load(),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(Space.screenMargin),
                        children: [
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order $displayOrderId',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: Space.xs),
                                Text(
                                  assessment?.deviceName ??
                                      SeedData.demoAssessment.deviceName,
                                  style: textTheme.bodyLarge,
                                ),
                                const SizedBox(height: Space.md),
                                Text(
                                  _offerLine(acceptedOffer),
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: Space.xs),
                                Text(
                                  'Handler: ${handler.name}'
                                  '${handler.verified ? ' · Verified' : ''}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: palette.muted,
                                  ),
                                ),
                                const SizedBox(height: Space.xs),
                                Text(
                                  'Payment: On handover',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: palette.muted,
                                  ),
                                ),
                                const SizedBox(height: Space.md),
                                Text(
                                  _expectedNetLine(acceptedOffer),
                                  style: textTheme.titleMedium?.copyWith(
                                    color: palette.ok,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Space.xl),
                          Text(
                            'Pickup window',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: Space.md),
                          for (var i = 0;
                              i < SeedData.pickupWindows.length;
                              i++) ...[
                            _PickupWindowTile(
                              label: SeedData.pickupWindows[i],
                              selected:
                                  _selectedWindow == SeedData.pickupWindows[i],
                              onTap: () => setState(
                                () =>
                                    _selectedWindow = SeedData.pickupWindows[i],
                              ),
                            ),
                            if (i < SeedData.pickupWindows.length - 1)
                              const SizedBox(height: Space.sm),
                          ],
                          const SizedBox(height: Space.xl),
                          AppCard(
                            color: palette.rustTint,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Symbols.lock,
                                  size: Sizes.icon,
                                  color: palette.rust,
                                ),
                                const SizedBox(width: Space.md),
                                Expanded(
                                  child: Text(
                                    'Your address and phone are shared with '
                                    '${handler.name} for this handover only.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: palette.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
          ),
          BottomActionBar(
            primaryLabel: 'Confirm transaction',
            onPrimary: acceptedOffer != null && handler != null && !_isSubmitting
                ? () => _confirm(handler: handler, offer: acceptedOffer)
                : null,
            isPrimaryLoading: _isSubmitting,
          ),
        ],
      ),
    );
  }
}

class _PickupWindowTile extends StatelessWidget {
  const _PickupWindowTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? palette.rustTint : palette.card,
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
              Icon(
                selected
                    ? Symbols.radio_button_checked
                    : Symbols.radio_button_unchecked,
                size: Sizes.icon,
                color: selected ? palette.rust : palette.muted,
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
