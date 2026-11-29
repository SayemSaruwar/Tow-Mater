import 'package:flutter/material.dart';

import '../models/evidence.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class EvidenceLabel extends StatelessWidget {
  const EvidenceLabel({
    super.key,
    required this.source,
  });

  final EvidenceSource source;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final color = switch (source) {
      EvidenceSource.observed => palette.ok,
      EvidenceSource.aiIdentified => palette.rust,
      EvidenceSource.youReported => palette.blue,
      EvidenceSource.modelEstimate => palette.muted,
      EvidenceSource.uncertain => palette.warn,
      EvidenceSource.marketReference => palette.muted,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        source.label,
        style: textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
