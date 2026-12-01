import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/widgets.dart';

/// Wraps the app router to render full-screen on narrow viewports (< 700 px),
/// inside a centred 390×844 phone frame on medium viewports (700–999 px), and
/// with an informational side panel on wide viewports (>= 1000 px).
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    super.key,
    required this.child,
  });

  final Widget child;

  static const double phoneBreakpoint = 700;
  static const double sidePanelBreakpoint = 1000;
  static const Size phoneFrameSize = Size(390, 844);
  static const double simulatedStatusBarHeight = 47;
  static const double _phoneCornerRadius = 36;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < phoneBreakpoint) {
          return child;
        }

        final palette = context.palette;
        final showSidePanel = width >= sidePanelBreakpoint;
        final existing = MediaQuery.of(context);
        final topPadding = math.max(
          existing.padding.top,
          simulatedStatusBarHeight,
        );
        final topViewPadding = math.max(
          existing.viewPadding.top,
          simulatedStatusBarHeight,
        );

        final phoneFrame = Container(
          width: phoneFrameSize.width,
          height: phoneFrameSize.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_phoneCornerRadius),
            border: Border.all(color: palette.line, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_phoneCornerRadius),
            child: Stack(
              children: [
                MediaQuery(
                  data: existing.copyWith(
                    size: phoneFrameSize,
                    padding: existing.padding.copyWith(top: topPadding),
                    viewPadding:
                        existing.viewPadding.copyWith(top: topViewPadding),
                  ),
                  child: child,
                ),
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: simulatedStatusBarHeight,
                  child: IgnorePointer(
                    child: _SimulatedStatusBar(),
                  ),
                ),
              ],
            ),
          ),
        );

        return Material(
          color: palette.bg,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showSidePanel) ...[
                      const _SidePanel(),
                      const SizedBox(width: Space.xl * 2),
                    ],
                    phoneFrame,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SimulatedStatusBar extends StatelessWidget {
  const _SimulatedStatusBar();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl + Space.sm),
      child: Row(
        children: [
          Text(
            '9:41',
            style: textTheme.labelMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Icon(
            Symbols.signal_cellular_alt,
            size: 16,
            color: palette.ink,
          ),
          const SizedBox(width: Space.xs),
          Icon(
            Symbols.wifi,
            size: 16,
            color: palette.ink,
          ),
          const SizedBox(width: Space.xs),
          Icon(
            Symbols.battery_full,
            size: 18,
            color: palette.ink,
          ),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    const steps = <(String, String)>[
      ('1', 'Scan'),
      ('2', 'Diagnose'),
      ('3', 'Get offers'),
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.xs,
            ),
            decoration: BoxDecoration(
              color: palette.rustTint,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              'TM',
              style: textTheme.labelLarge?.copyWith(color: palette.rust),
            ),
          ),
          const SizedBox(height: Space.md),
          Text('Tow-Mater', style: textTheme.headlineLarge),
          const SizedBox(height: Space.xs),
          Text(
            'Assess it. Decide. Recover.',
            style: textTheme.titleMedium?.copyWith(color: palette.rust),
          ),
          const SizedBox(height: Space.md),
          Text(
            'Mobile-first demo of the Tow-Mater app',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Container(
                        width: Space.xl + Space.xs,
                        height: Space.xl + Space.xs,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.rustTint,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          steps[i].$1,
                          style: textTheme.labelLarge?.copyWith(
                            color: palette.rust,
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Text(steps[i].$2, style: textTheme.titleSmall),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
