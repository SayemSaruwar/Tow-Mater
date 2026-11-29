import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/evidence.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class StatusCircle extends StatelessWidget {
  const StatusCircle({
    super.key,
    required this.status,
    this.size,
  });

  final FindingStatus status;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final circleSize = size ?? (Sizes.icon + Space.sm);

    final (Color color, IconData? icon, String? glyph) = switch (status) {
      FindingStatus.ok => (palette.ok, Symbols.check, null),
      FindingStatus.warn => (palette.warn, null, '!'),
      FindingStatus.bad => (palette.bad, Symbols.close, null),
      FindingStatus.unknown => (palette.muted, null, '?'),
      FindingStatus.reported => (palette.blue, null, 'i'),
    };

    return Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: circleSize * 0.56, color: color, weight: 600)
          : Text(
              glyph!,
              style: textTheme.titleSmall?.copyWith(
                color: color,
                height: 1,
              ),
            ),
    );
  }
}
