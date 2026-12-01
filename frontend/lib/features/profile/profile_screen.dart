import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/providers.dart';
import '../../data/repositories/repositories.dart';
import '../../data/seed/seed_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatCompactTaka(int amountBdt) {
    if (amountBdt >= 1000) {
      return '৳${(amountBdt / 1000).toStringAsFixed(1)}k';
    }
    return formatTaka(amountBdt);
  }

  Future<void> _pickPickupArea(
    BuildContext context,
    ProfileProvider profileProvider,
  ) async {
    final chosen = await AppBottomSheet.show<String>(
      context: context,
      title: 'Default pickup area',
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: SeedData.pickupAreas.map((area) {
            final selected = area == profileProvider.pickupArea;
            return ListRow(
              title: area,
              trailing: selected
                  ? Icon(
                      Symbols.check,
                      size: Sizes.icon,
                      color: palette.rust,
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(area),
            );
          }).toList(growable: false),
        );
      },
    );

    if (chosen != null && context.mounted) {
      await profileProvider.setPickupArea(chosen);
    }
  }

  Future<void> _confirmResetDemo(BuildContext context) async {
    final confirmed = await AppBottomSheet.show<bool>(
      context: context,
      title: 'Reset demo?',
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        final textTheme = Theme.of(sheetContext).textTheme;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'This restores all seeded assessments, offers, orders, marketplace bids, and profile settings.',
              style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: Space.xl),
            AppButton.primary(
              label: 'Reset demo',
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: Space.md),
            AppButton.secondary(
              label: 'Cancel',
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    resetDemo(
      assessments: context.read<AssessmentRepository>(),
      offers: context.read<OfferRepository>(),
      orders: context.read<OrderRepository>(),
      marketplace: context.read<MarketplaceRepository>(),
      profile: context.read<ProfileRepository>(),
    );
    context.read<AssessmentProvider>().reset();
    context.read<OrderProvider>().load();
    context.read<MarketplaceProvider>().reset();
    context.read<ProfileProvider>().reset();
    context.read<HandlerProvider>().load();

    context.go('/home');
    AppToast.success(context, 'Demo reset');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final assessmentProvider = context.watch<AssessmentProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final impact = assessmentProvider.impact;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: textTheme.headlineLarge),
              const SizedBox(height: Space.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your impact', style: textTheme.titleMedium),
                    const SizedBox(height: Space.md),
                    Row(
                      children: [
                        Expanded(
                          child: _ImpactStat(
                            value: '${impact.assessmentsCount}',
                            label: 'Assessments',
                          ),
                        ),
                        Expanded(
                          child: _ImpactStat(
                            value: _formatCompactTaka(impact.recoveredBdt),
                            label: 'Recovered',
                          ),
                        ),
                        Expanded(
                          child: _ImpactStat(
                            value: '${impact.divertedKg} kg',
                            label: 'Diverted',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                'Simulated demo data',
                style: textTheme.bodySmall?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.xl),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListRow(
                      leading: Icon(
                        Symbols.location_on,
                        size: Sizes.icon,
                        color: palette.muted,
                      ),
                      title: 'Default pickup area',
                      trailingText: profileProvider.pickupArea,
                      showChevron: true,
                      onTap: () => _pickPickupArea(context, profileProvider),
                    ),
                    const Divider(),
                    ListRow(
                      leading: Icon(
                        Symbols.verified_user,
                        size: Sizes.icon,
                        color: palette.muted,
                      ),
                      title: 'Verified handlers',
                      showChevron: true,
                      onTap: () => context.push('/profile/handlers'),
                    ),
                    const Divider(),
                    SwitchRow(
                      title: 'Notifications',
                      value: profileProvider.notificationsEnabled,
                      onChanged: profileProvider.setNotificationsEnabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListRow(
                  leading: Icon(
                    Symbols.restart_alt,
                    size: Sizes.icon,
                    color: palette.bad,
                  ),
                  title: 'Reset demo',
                  onTap: () => _confirmResetDemo(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImpactStat extends StatelessWidget {
  const _ImpactStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: textTheme.titleLarge),
        const SizedBox(height: Space.xs),
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: palette.muted),
        ),
      ],
    );
  }
}
