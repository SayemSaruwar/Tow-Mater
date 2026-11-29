import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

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
              Text('Assessments', style: textTheme.headlineLarge),
              const SizedBox(height: Space.sm),
              Text(
                'Your recoveries (placeholder)',
                style: textTheme.bodyLarge?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
