import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
              Text('Tow-Mater', style: textTheme.headlineLarge),
              const SizedBox(height: Space.sm),
              Text(
                'Home (placeholder)',
                style: textTheme.bodyLarge?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.xl),
              AppButton.primary(
                label: 'Start assessment',
                onPressed: () => context.go('/assess/new'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
