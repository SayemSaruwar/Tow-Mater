import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/models/evidence.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';

class ComponentsGalleryScreen extends StatelessWidget {
  const ComponentsGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Components Gallery')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Theme(
                    data: AppTheme.light,
                    child: const _GalleryColumn(title: 'Light'),
                  ),
                ),
                Expanded(
                  child: Theme(
                    data: AppTheme.dark,
                    child: const _GalleryColumn(title: 'Dark'),
                  ),
                ),
              ],
            );
          }

          return ListView(
            children: [
              Theme(
                data: AppTheme.light,
                child: const _GalleryColumn(title: 'Light', shrinkWrap: true),
              ),
              Theme(
                data: AppTheme.dark,
                child: const _GalleryColumn(title: 'Dark', shrinkWrap: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GalleryColumn extends StatefulWidget {
  const _GalleryColumn({
    required this.title,
    this.shrinkWrap = false,
  });

  final String title;
  final bool shrinkWrap;

  @override
  State<_GalleryColumn> createState() => _GalleryColumnState();
}

class _GalleryColumnState extends State<_GalleryColumn> {
  bool _chipSelected = true;
  int _segment = 0;
  bool _switchValue = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: palette.bg,
      child: SingleChildScrollView(
        physics: widget.shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(Space.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: textTheme.displayLarge),
            const SizedBox(height: Space.xl),

            _SectionTitle('01 / Buttons'),
            AppButton.primary(label: 'Continue', onPressed: () {}),
            const SizedBox(height: Space.sm),
            const AppButton.primary(label: 'Disabled', onPressed: null),
            const SizedBox(height: Space.sm),
            AppButton.primary(
              label: 'Loading',
              isLoading: true,
              onPressed: () {},
            ),
            const SizedBox(height: Space.sm),
            AppButton.secondary(label: 'Secondary', onPressed: () {}),
            const SizedBox(height: Space.sm),
            AppButton.text(label: 'Text action', onPressed: () {}),
            const SizedBox(height: Space.xl),

            _SectionTitle('02 / Chips'),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                AppChip(
                  label: 'Phone',
                  icon: Symbols.smartphone,
                  selected: _chipSelected,
                  onTap: () => setState(() => _chipSelected = !_chipSelected),
                ),
                AppChip(
                  label: 'Laptop',
                  icon: Symbols.laptop_mac,
                  selected: !_chipSelected,
                  onTap: () => setState(() => _chipSelected = !_chipSelected),
                ),
              ],
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('03 / Segmented control'),
            AppSegmented<int>(
              value: _segment,
              onChanged: (v) => setState(() => _segment = v),
              segments: const [
                AppSegment(value: 0, label: 'Overview'),
                AppSegment(value: 1, label: 'Evidence'),
                AppSegment(value: 2, label: 'Offers'),
              ],
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('04 / Status circles'),
            Wrap(
              spacing: Space.md,
              children: [
                for (final status in FindingStatus.values)
                  StatusCircle(status: status),
              ],
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('05 / Evidence labels'),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final source in EvidenceSource.values)
                  EvidenceLabel(source: source),
              ],
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('06 / Market-data badge'),
            const SimulatedDataBadge(),
            const SizedBox(height: Space.xl),

            _SectionTitle('07 / Card & List rows'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListRow(
                    leading: const StatusCircle(status: FindingStatus.ok),
                    title: 'Display condition',
                    subtitle: 'No visible damage',
                    trailingText: 'Good',
                    showChevron: true,
                    onTap: () {},
                  ),
                  const Divider(),
                  SwitchRow(
                    title: 'Notifications',
                    subtitle: 'Updates on offers and pickup',
                    value: _switchValue,
                    onChanged: (v) => setState(() => _switchValue = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('08 / Dark hero card'),
            HeroCard(
              badgeLabel: 'Recommended',
              title: 'Estimated resale value',
              value: formatTakaRange(5200, 7300),
              caption: 'Based on the evidence available',
              confidenceLabel: 'Medium confidence · 78%',
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('09 / Recent assessment'),
            SizedBox(
              width: 190,
              child: RecentAssessmentRow(
                deviceLabel: 'Phone',
                title: 'Galaxy A13',
                statusText: 'Step 3 of 7',
                amountOrAction: 'Continue',
                isActionHighlighted: true,
                onTap: () {},
              ),
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('10 / Offer row & Best offer card'),
            BestOfferCard(
              handlerName: 'Dhaka Device Repair Hub',
              amountText: formatTaka(1700),
              subtitle: 'Repair quote · net to you ${formatTaka(6500)}',
              metaText: '1.8 km · Verified · 84 cases done',
              onPrimary: () {},
              onSecondary: () {},
            ),
            const SizedBox(height: Space.sm),
            OfferRow(
              rank: 2,
              handlerName: 'Mirpur Mobile Traders',
              subtitle: 'Buy as-is · 5.1 km · 143 done',
              amountText: formatTaka(6100),
              netText: 'net ${formatTaka(6100)}',
              onTap: () {},
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('11 / Flow header & Bottom action bar'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  FlowHeader(
                    title: 'Device assessment',
                    currentStep: 3,
                    onBack: () {},
                    onClose: () {},
                  ),
                  const SizedBox(height: Space.lg),
                  BottomActionBar(
                    secondaryLabel: 'Back',
                    onSecondary: () {},
                    primaryLabel: 'Continue',
                    onPrimary: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.xl),

            _SectionTitle('12 / Toast & Bottom sheet'),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: 'Success toast',
                    onPressed: () =>
                        AppToast.success(context, 'Assessment saved'),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Error toast',
                    onPressed: () =>
                        AppToast.error(context, 'Upload failed. Try again.'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            AppButton.secondary(
              label: 'Open bottom sheet',
              onPressed: () => AppBottomSheet.show<void>(
                context: context,
                title: 'Save your assessment?',
                builder: (sheetContext) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keep your photos, evidence and estimate together.',
                      style: Theme.of(sheetContext).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: Space.lg),
                    AppButton.primary(
                      label: 'Save assessment',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Text(
        text,
        style: textTheme.labelSmall?.copyWith(color: palette.muted),
      ),
    );
  }
}
