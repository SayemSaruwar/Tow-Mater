import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/marketplace_provider.dart';
import 'bid_sheet.dart';

class MarketplaceDetailScreen extends StatefulWidget {
  const MarketplaceDetailScreen({
    super.key,
    required this.caseId,
  });

  final String caseId;

  @override
  State<MarketplaceDetailScreen> createState() =>
      _MarketplaceDetailScreenState();
}

class _MarketplaceDetailScreenState extends State<MarketplaceDetailScreen> {
  MarketplaceCase? _item;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final loaded =
        await context.read<MarketplaceProvider>().loadById(widget.caseId);
    if (!mounted) return;

    setState(() {
      _item = loaded;
      _isLoading = false;
      _error = loaded == null ? 'Listing not found.' : null;
    });
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/marketplace');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<MarketplaceProvider>();
    final item = provider.byId(widget.caseId) ?? _item;
    final submittedBid = item != null ? provider.submittedBidFor(item.id) : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _goBack,
            icon: Icon(
              Symbols.chevron_left,
              size: Sizes.icon,
              color: palette.ink,
            ),
            tooltip: 'Back',
          ),
          title: Text(item?.deviceName ?? widget.caseId),
        ),
        body: _buildBody(context, item, palette, textTheme),
        bottomNavigationBar: item != null && !_isLoading && _error == null
            ? BottomActionBar(
                primaryLabel: submittedBid != null
                    ? 'Offer of ${formatTaka(submittedBid)} sent'
                    : 'Submit offer',
                onPrimary: () => showMarketplaceBidSheet(context, item),
              )
            : null,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MarketplaceCase? item,
    AppPalette palette,
    TextTheme textTheme,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null || item == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? 'Listing not found.', style: textTheme.bodyLarge),
              const SizedBox(height: Space.md),
              AppButton.secondary(
                label: 'Retry',
                expand: false,
                onPressed: _load,
              ),
            ],
          ),
        ),
      );
    }

    final findings = item.findings;
    final observedCount =
        findings.where((f) => f.source == EvidenceSource.observed).length;
    final reportedCount =
        findings.where((f) => f.source == EvidenceSource.youReported).length;
    final uncertainCount =
        findings.where((f) => f.source == EvidenceSource.uncertain).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SimulatedDataBadge(),
          const SizedBox(height: Space.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.id} · v${item.assessmentVersion}',
                  style: textTheme.labelLarge?.copyWith(color: palette.rust),
                ),
                const SizedBox(height: Space.xs),
                Text(item.deviceName, style: textTheme.titleLarge),
                const SizedBox(height: Space.xs),
                Text(
                  '${item.condition} condition · ${item.area} · ${item.distanceKm} km',
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
                const SizedBox(height: Space.md),
                Text(
                  'Expected recovery ${formatTaka(item.expectedBdt)}',
                  style: textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),
          Text('Evidence report', style: textTheme.titleLarge),
          const SizedBox(height: Space.sm),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: _SummaryCountCell(
                    source: EvidenceSource.observed,
                    count: observedCount,
                  ),
                ),
                Expanded(
                  child: _SummaryCountCell(
                    source: EvidenceSource.youReported,
                    count: reportedCount,
                  ),
                ),
                Expanded(
                  child: _SummaryCountCell(
                    source: EvidenceSource.uncertain,
                    count: uncertainCount,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Findings', style: textTheme.titleMedium),
              Text(
                'Confidence',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < findings.length; i++) ...[
                  if (i > 0) const Divider(),
                  _ListingFindingRow(finding: findings[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCountCell extends StatelessWidget {
  const _SummaryCountCell({
    required this.source,
    required this.count,
  });

  final EvidenceSource source;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$count', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.xs),
        EvidenceLabel(source: source),
      ],
    );
  }
}

class _ListingFindingRow extends StatelessWidget {
  const _ListingFindingRow({required this.finding});

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isUserReported = finding.source == EvidenceSource.youReported ||
        finding.confidence == null;
    final confidenceText = isUserReported
        ? 'n/a'
        : '${(finding.confidence! * 100).round()}%';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        children: [
          StatusCircle(status: finding.status),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(finding.label, style: textTheme.titleSmall),
                    EvidenceLabel(source: finding.source),
                  ],
                ),
                const SizedBox(height: Space.xs),
                Text(
                  finding.title,
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Text(
            confidenceText,
            style: textTheme.titleSmall?.copyWith(
              color: isUserReported ? palette.muted : palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
