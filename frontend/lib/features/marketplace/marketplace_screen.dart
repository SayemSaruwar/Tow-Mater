import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/marketplace_provider.dart';

enum _MarketplaceFilter {
  all('All'),
  buy('Buy'),
  repair('Repair'),
  scrap('Scrap');

  const _MarketplaceFilter(this.label);
  final String label;
}

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _MarketplaceFilter _filter = _MarketplaceFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  _MarketplaceFilter _categoryFor(MarketplaceCase c) {
    switch (c.condition.toLowerCase()) {
      case 'good':
        return _MarketplaceFilter.buy;
      case 'fair':
        return _MarketplaceFilter.repair;
      default:
        return _MarketplaceFilter.scrap;
    }
  }

  Future<void> _openBidSheet(
    BuildContext context,
    MarketplaceCase item,
  ) async {
    await AppBottomSheet.show<void>(
      context: context,
      title: item.deviceName,
      builder: (sheetContext) => _BidSheetContent(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final provider = context.watch<MarketplaceProvider>();
    final normalized = _query.trim().toLowerCase();

    final filtered = provider.cases.where((c) {
      if (_filter != _MarketplaceFilter.all && _categoryFor(c) != _filter) {
        return false;
      }
      if (normalized.isNotEmpty) {
        return c.deviceName.toLowerCase().contains(normalized) ||
            c.area.toLowerCase().contains(normalized) ||
            c.id.toLowerCase().contains(normalized);
      }
      return true;
    }).toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Marketplace', style: textTheme.headlineLarge),
              const SizedBox(height: Space.xs),
              Text(
                'Open near you',
                style: textTheme.bodyLarge?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.sm),
              const SimulatedDataBadge(),
              const SizedBox(height: Space.md),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search open cases',
                  prefixIcon: const Icon(Symbols.search, size: Sizes.icon),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Symbols.close, size: Sizes.icon),
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: Space.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _MarketplaceFilter.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: Space.sm),
                      AppChip(
                        label: _MarketplaceFilter.values[i].label,
                        selected: _filter == _MarketplaceFilter.values[i],
                        onTap: () => setState(
                          () => _filter = _MarketplaceFilter.values[i],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
              Expanded(
                child: _buildList(context, provider, filtered),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    MarketplaceProvider provider,
    List<MarketplaceCase> items,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.error!.message, style: textTheme.bodyLarge),
            const SizedBox(height: Space.md),
            AppButton.secondary(
              label: 'Retry',
              expand: false,
              onPressed: provider.load,
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          'No matching cases',
          style: textTheme.titleMedium?.copyWith(color: palette.muted),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.md),
      itemBuilder: (context, index) {
        final item = items[index];
        final submittedBid = provider.submittedBidFor(item.id);
        final category = _categoryFor(item);

        return AppCard(
          onTap: () => _openBidSheet(context, item),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(item.deviceName, style: textTheme.titleMedium),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.sm,
                            vertical: Space.xs / 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.bg,
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Text(
                            category.label,
                            style: textTheme.labelSmall
                                ?.copyWith(color: palette.muted),
                          ),
                        ),
                        if (submittedBid != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.sm,
                              vertical: Space.xs / 2,
                            ),
                            decoration: BoxDecoration(
                              color: palette.ok.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(Radii.pill),
                            ),
                            child: Text(
                              'Offer sent',
                              style: textTheme.labelSmall
                                  ?.copyWith(color: palette.ok),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      '${item.condition} · ${item.area} · ${item.distanceKm} km',
                      style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.md),
              Text(
                formatTaka(item.expectedBdt),
                style: textTheme.titleSmall,
              ),
            ],
          ),
        );
      },
    );
  }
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
                StatusCircle(status: FindingStatus.ok),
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
