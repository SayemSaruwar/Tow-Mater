import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../data/providers/handler_provider.dart';
import '../exchange/offers/offer_sheets.dart';

class HandlersScreen extends StatelessWidget {
  const HandlersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<HandlerProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
          icon: Icon(Symbols.chevron_left, size: Sizes.icon, color: palette.ink),
          tooltip: 'Back',
        ),
        title: const Text('Handlers'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(Space.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verified partners',
              style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: Space.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AppChip(
                    label: 'All',
                    selected: provider.filter == null,
                    onTap: () => provider.load(),
                  ),
                  for (final type in HandlerType.values) ...[
                    const SizedBox(width: Space.sm),
                    AppChip(
                      label: type.label,
                      selected: provider.filter == type,
                      onTap: () => provider.load(type),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Space.lg),
            Expanded(
              child: _buildList(context, provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, HandlerProvider provider) {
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
              onPressed: () => provider.load(provider.filter),
            ),
          ],
        ),
      );
    }

    if (provider.isEmpty) {
      return Center(
        child: Text(
          'No handlers found',
          style: textTheme.titleMedium?.copyWith(color: palette.muted),
        ),
      );
    }

    return ListView.separated(
      itemCount: provider.handlers.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.md),
      itemBuilder: (context, index) {
        final handler = provider.handlers[index];
        return AppCard(
          padding: EdgeInsets.zero,
          child: ListRow(
            title: handler.name,
            subtitle:
                '${handler.distanceKm} km · ${handler.casesDone} cases done',
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.sm,
                vertical: Space.xs / 2,
              ),
              decoration: BoxDecoration(
                color: palette.bg,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                handler.type.label,
                style: textTheme.labelSmall?.copyWith(color: palette.muted),
              ),
            ),
            showChevron: true,
            onTap: () => showHandlerSheet(context, handler: handler),
          ),
        );
      },
    );
  }
}
