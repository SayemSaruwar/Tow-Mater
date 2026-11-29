import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Marketplace', style: textTheme.headlineLarge),
              const SizedBox(height: Space.sm),
              Text(
                'Open near you (placeholder)',
                style: textTheme.bodyLarge?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
