import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class SimulatedDataBadge extends StatelessWidget {
  const SimulatedDataBadge({
    super.key,
    this.label = 'Simulated market data',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: palette.rustTint,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(color: palette.rust),
      ),
    );
  }
}
