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
import '../../../data/seed/seed_data.dart';
import '../order/exchange_header.dart';
import 'offer_sheets.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  static const int _totalHandlers = 4;

  Offer? _selectedOffer;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final handlerProvider = context.read<HandlerProvider>();
      if (handlerProvider.handlers.isEmpty && !handlerProvider.isLoading) {
        handlerProvider.load();
      }
      context.read<OfferProvider>().watchOffers(widget.assessmentId);
    });
  }

  Handler _resolveHandler(HandlerProvider provider, String handlerId) {
    return provider.byId(handlerId) ??
        SeedData.handlers.firstWhere(
          (h) => h.id == handlerId,
          orElse: () => SeedData.handlers.first,
        );
  }

  bool _sameOffer(Offer a, Offer b) =>
      a.handlerId == b.handlerId &&
      a.kind == b.kind &&
      a.amountBdt == b.amountBdt;

  Future<void> _acceptOffer(Offer offer) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final offerProvider = context.read<OfferProvider>();
    await offerProvider.accept(offer);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (offerProvider.error != null) {
      AppToast.error(context, offerProvider.error!.message);
      return;
    }

    context.go('/assess/${widget.assessmentId}/order/confirm');
  }

  Future<void> _openOfferDetails(Offer offer, Handler handler) async {
    final accepted = await showOfferDetailSheet(
      context,
      offer: offer,
      handler: handler,
    );
    if (accepted && mounted) {
      await _acceptOffer(offer);
    }
  }

  Future<void> _keepDevice() async {
    if (_isSubmitting) return;
    final confirmed = await showKeepDeviceSheet(context);
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    final assessmentProvider = context.read<AssessmentProvider>();
    await assessmentProvider.closeWithoutHandover(widget.assessmentId);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (assessmentProvider.error != null) {
      AppToast.error(context, assessmentProvider.error!.message);
      return;
    }

    context.go('/home');
    AppToast.success(context, 'Assessment closed. Valuation kept on file.');
  }

  @override
  Widget build(BuildContext context) {
    final offerProvider = context.watch<OfferProvider>();
    final handlerProvider = context.watch<HandlerProvider>();
    final assessment =
        context.watch<AssessmentProvider>().byId(widget.assessmentId);
    final isExpired = assessment?.isExpired ?? false;

    final sorted = offerProvider.sortedOffers;
    final selectedOffer = _selectedOffer != null &&
            sorted.any((o) => _sameOffer(o, _selectedOffer!))
        ? sorted.firstWhere((o) => _sameOffer(o, _selectedOffer!))
        : (sorted.isNotEmpty ? sorted.first : null);

    return Scaffold(
      body: Column(
        children: [
          ExchangeHeader(
            title: 'Offers',
            onBack: () => context.go('/assess/${widget.assessmentId}/report'),
          ),
          if (isExpired)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.screenMargin,
                Space.md,
                Space.screenMargin,
                0,
              ),
              child: AppCard(
                color: context.palette.rustTint,
                padding: const EdgeInsets.all(Space.md),
                child: Text(
                  'Valuation expired. Refresh to continue.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: context.palette.bad),
                ),
              ),
            ),
          Expanded(
            child: _buildBody(
              context,
              offerProvider: offerProvider,
              handlerProvider: handlerProvider,
              sorted: sorted,
              selectedOffer: selectedOffer,
              isExpired: isExpired,
            ),
          ),
          BottomActionBar(
            primaryLabel: 'Accept',
            onPrimary: selectedOffer != null && !_isSubmitting && !isExpired
                ? () => _acceptOffer(selectedOffer)
                : null,
            isPrimaryLoading: _isSubmitting,
            secondaryLabel: 'Keep the device instead',
            onSecondary: _isSubmitting ? null : _keepDevice,
            secondaryFlex: 3,
            primaryFlex: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required OfferProvider offerProvider,
    required HandlerProvider handlerProvider,
    required List<Offer> sorted,
    required Offer? selectedOffer,
    required bool isExpired,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (offerProvider.error != null && sorted.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SimulatedDataBadge(),
              const SizedBox(height: Space.lg),
              Icon(
                Symbols.error_outline,
                size: Sizes.icon,
                color: palette.bad,
              ),
              const SizedBox(height: Space.md),
              Text(
                offerProvider.error!.message,
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.lg),
              AppButton.primary(
                label: 'Retry',
                expand: false,
                onPressed: () => offerProvider.watchOffers(
                  widget.assessmentId,
                  force: true,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (sorted.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SimulatedDataBadge(),
              const SizedBox(height: Space.xl),
              SizedBox(
                width: Space.xl * 1.5,
                height: Space.xl * 1.5,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
                ),
              ),
              const SizedBox(height: Space.lg),
              Text(
                'Waiting for offers…',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.sm),
              Text(
                '0 of $_totalHandlers handlers have responded',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final bestOffer = sorted.first;
    final bestHandler = _resolveHandler(handlerProvider, bestOffer.handlerId);

    return ListView(
      padding: const EdgeInsets.all(Space.screenMargin),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${sorted.length} of $_totalHandlers handlers have responded',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ),
            const SimulatedDataBadge(),
          ],
        ),
        const SizedBox(height: Space.lg),
        BestOfferCard(
          handlerName: bestHandler.name,
          amountText: formatTaka(bestOffer.amountBdt),
          subtitle:
              '${bestOffer.kind.label} · net to you ${formatTaka(bestOffer.netToUserBdt)}',
          metaText:
              '${bestHandler.distanceKm} km · '
              '${bestHandler.verified ? 'Verified · ' : ''}'
              '${bestHandler.casesDone} cases done',
          onPrimary:
              _isSubmitting || isExpired ? null : () => _acceptOffer(bestOffer),
          onSecondary: () => _openOfferDetails(bestOffer, bestHandler),
          onHandlerTap: () => showHandlerSheet(context, handler: bestHandler),
        ),
        const SizedBox(height: Space.xl),
        Text(
          'All offers, ranked',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: Space.md),
        for (var i = 0; i < sorted.length; i++) ...[
          Builder(
            builder: (context) {
              final offer = sorted[i];
              final handler = _resolveHandler(handlerProvider, offer.handlerId);
              final isSelected =
                  selectedOffer != null && _sameOffer(offer, selectedOffer);

              return OfferRow(
                rank: i + 1,
                handlerName: handler.name,
                subtitle:
                    '${offer.kind.label} · ${handler.distanceKm} km · '
                    '${handler.casesDone} done',
                amountText: formatTaka(offer.amountBdt),
                netText: 'net ${formatTaka(offer.netToUserBdt)}',
                highlighted: isSelected,
                onTap: () => setState(() => _selectedOffer = offer),
                onHandlerTap: () => showHandlerSheet(context, handler: handler),
                onInfoTap: () => _openOfferDetails(offer, handler),
              );
            },
          ),
          if (i < sorted.length - 1) const SizedBox(height: Space.sm),
        ],
      ],
    );
  }
}
