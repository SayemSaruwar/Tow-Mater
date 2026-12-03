import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_tokens.dart';

/// Fixed warm-dark palette for the desktop/tablet web landing backdrop and
/// informational side panels. The phone app inside keeps using [AppTheme].
class LandingColors {
  const LandingColors._();

  static const Color backdrop = Color(0xFF151110);
  static const Color panelCard = Color(0xFF1E1A18);
  static const Color headline = Color(0xFFFFFFFF);
  static const Color body = Color(0xFF9A9390);
  static const Color accent = Color(0xFFC2571A);
  static const Color frameBorder = Color(0xFF2D2724);
  static const Color timelineLine = Color(0xFF332D2A);
  static const Color dynamicIsland = Color(0xFF000000);
}

/// Wraps the app router to render:
/// - `< 700 px`: full-screen app with no backdrop or frame.
/// - `700–1199 px`: centred `390×844` phone frame with a compact header above it.
/// - `>= 1200 px`: three-column landing layout (left panel, phone frame, right panel).
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({super.key, required this.child});

  final Widget child;

  static const double phoneBreakpoint = 700;
  static const double threeColumnBreakpoint = 1200;
  static const double _wideGapBreakpoint = 1360;
  static const Size phoneFrameSize = Size(370, 844);
  static const double _phoneFrameWidth = 370;
  static const double _minPhoneHeight = 560;
  static const double _maxPhoneHeight = 900;
  static const double _desktopVerticalMarginTotal = 24;
  static const double _verticalMarginTotal = 40;
  static const double _compactHeaderHeight = 76;
  static const double _compactHeaderGap = 16;
  static const double simulatedStatusBarHeight = 47;
  static const double _phoneCornerRadius = 36;
  static const double _panelWidth = 360;
  static const double _columnGap = 72;
  static const double _compactColumnGap = 48;
  static const double _panelCardRadius = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        if (width < phoneBreakpoint) {
          return child;
        }

        final existing = MediaQuery.of(context);
        final topPadding = math.max(
          existing.padding.top,
          simulatedStatusBarHeight,
        );
        final topViewPadding = math.max(
          existing.viewPadding.top,
          simulatedStatusBarHeight,
        );

        Widget buildPhoneFrame(Size frameSize) {
          return Container(
            width: frameSize.width,
            height: frameSize.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_phoneCornerRadius),
              border: Border.all(color: LandingColors.frameBorder, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_phoneCornerRadius),
              child: Stack(
                children: [
                  MediaQuery(
                    data: existing.copyWith(
                      size: frameSize,
                      padding: existing.padding.copyWith(top: topPadding),
                      viewPadding: existing.viewPadding.copyWith(
                        top: topViewPadding,
                      ),
                    ),
                    child: child,
                  ),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: simulatedStatusBarHeight,
                    child: IgnorePointer(
                      child: ExcludeSemantics(child: _SimulatedStatusBar()),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final isThreeColumn = width >= threeColumnBreakpoint;

        if (isThreeColumn) {
          final availableHeight = math.max(
            0.0,
            height - _desktopVerticalMarginTotal,
          );
          final columnGap = width < _wideGapBreakpoint
              ? _compactColumnGap
              : _columnGap;
          final availableRowWidth = math.max(0.0, width - 48);
          final fullRowWidth =
              _panelWidth * 2 + columnGap * 2 + _phoneFrameWidth;
          final widthScale = math.min(1.0, availableRowWidth / fullRowWidth);

          const targetDesktopPhoneHeight = 900.0;
          final heightScale = availableHeight >= 860.0
              ? 1.0
              : availableHeight / targetDesktopPhoneHeight;
          final scale = math.min(heightScale, widthScale);

          final phoneHeight = scale > 0
              ? (availableHeight / scale).clamp(560.0, _maxPhoneHeight)
              : _minPhoneHeight;
          final phoneFrame = buildPhoneFrame(
            Size(_phoneFrameWidth, phoneHeight),
          );

          Widget buildPanel(Widget panel) {
            return _InformationalWrapper(
              child: SizedBox(width: _panelWidth, child: panel),
            );
          }

          return Material(
            color: LandingColors.backdrop,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      buildPanel(const _LeftPanel()),
                      SizedBox(width: columnGap),
                      phoneFrame,
                      SizedBox(width: columnGap),
                      buildPanel(const _RightPanel()),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // 700–1199 px: compact header above centred, height-responsive phone frame.
        final compactPhoneHeight =
            (height -
                    _compactHeaderHeight -
                    _compactHeaderGap -
                    _verticalMarginTotal)
                .clamp(_minPhoneHeight, _maxPhoneHeight);
        final phoneFrame = buildPhoneFrame(
          Size(_phoneFrameWidth, compactPhoneHeight),
        );

        return Material(
          color: LandingColors.backdrop,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _InformationalWrapper(child: _CompactHeader()),
                    const SizedBox(height: _compactHeaderGap),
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

class _InformationalWrapper extends StatelessWidget {
  const _InformationalWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      canRequestFocus: false,
      skipTraversal: true,
      child: child,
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
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              Text(
                '9:41',
                style: textTheme.labelMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(Symbols.signal_cellular_alt, size: 16, color: palette.ink),
              const SizedBox(width: Space.xs),
              Icon(Symbols.wifi, size: 16, color: palette.ink),
              const SizedBox(width: Space.xs),
              Icon(Symbols.battery_full, size: 18, color: palette.ink),
            ],
          ),
          Container(
            width: 90,
            height: 26,
            decoration: BoxDecoration(
              color: LandingColors.dynamicIsland,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.xs,
            ),
            decoration: BoxDecoration(
              color: LandingColors.accent,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              'TM',
              style: textTheme.labelLarge?.copyWith(
                color: LandingColors.headline,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: Space.md),
        SelectableText(
          'Tow-Mater',
          style: textTheme.titleMedium?.copyWith(color: LandingColors.headline),
        ),
      ],
    );
  }
}

class _CompactHeader extends StatelessWidget {
  const _CompactHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _BrandRow(),
        const SizedBox(height: Space.sm),
        SelectableText(
          'Assess it. Decide. Recover.',
          style: textTheme.titleSmall?.copyWith(color: LandingColors.body),
        ),
      ],
    );
  }
}

class _LeftPanel extends StatelessWidget {
  const _LeftPanel();

  static const _steps = <(String, String, String)>[
    ('1', 'Scan', 'Guided photos of the device and its label'),
    ('2', 'Diagnose', 'Evidence-labelled report with a confidence score'),
    ('3', 'Get offers', 'Compare repair, resale and recycling offers'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _BrandRow(),
        const SizedBox(height: Space.xl),
        SelectableText(
          'Assess it. Decide.',
          style: textTheme.displayLarge?.copyWith(
            color: LandingColors.headline,
            height: 1.12,
          ),
        ),
        SelectableText(
          'Recover.',
          style: textTheme.displayLarge?.copyWith(
            color: LandingColors.accent,
            height: 1.12,
          ),
        ),
        const SizedBox(height: Space.lg),
        SelectableText(
          'Know whether a broken device should be sold, repaired or recycled, '
          'and who will pay for it, before you hand it over.',
          style: textTheme.bodyLarge?.copyWith(
            color: LandingColors.body,
            height: 1.5,
          ),
        ),
        const SizedBox(height: Space.xl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Space.xl),
          decoration: BoxDecoration(
            color: LandingColors.panelCard,
            borderRadius: BorderRadius.circular(
              ResponsiveShell._panelCardRadius,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How it works',
                style: textTheme.titleMedium?.copyWith(
                  color: LandingColors.headline,
                ),
              ),
              const SizedBox(height: Space.lg),
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(height: Space.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: LandingColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          _steps[i].$1,
                          style: textTheme.labelSmall?.copyWith(
                            color: LandingColors.headline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _steps[i].$2,
                            style: textTheme.titleSmall?.copyWith(
                              color: LandingColors.headline,
                            ),
                          ),
                          const SizedBox(height: Space.xs / 2),
                          Text(
                            _steps[i].$3,
                            style: textTheme.bodyMedium?.copyWith(
                              color: LandingColors.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RightPanel extends StatelessWidget {
  const _RightPanel();

  static const _timeline = <(String, String)>[
    ('AI reads photos and the label', 'Structured evidence'),
    (
      'Deterministic engine calculates net value',
      'Sell as-is · Repair & resell · Recycle',
    ),
    ('You choose', 'Offers from verified handlers'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          "WHY IT'S DIFFERENT",
          style: textTheme.labelSmall?.copyWith(
            color: LandingColors.accent,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: Space.sm),
        SelectableText(
          'The decision layer before handoff',
          style: textTheme.headlineLarge?.copyWith(
            color: LandingColors.headline,
            height: 1.18,
          ),
        ),
        const SizedBox(height: Space.md),
        SelectableText(
          'Existing channels collect or buy devices. Tow-Mater tells you which '
          'route is worth it first.',
          style: textTheme.bodyLarge?.copyWith(
            color: LandingColors.body,
            height: 1.5,
          ),
        ),
        const SizedBox(height: Space.xl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Space.xl),
          decoration: BoxDecoration(
            color: LandingColors.panelCard,
            borderRadius: BorderRadius.circular(
              ResponsiveShell._panelCardRadius,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How the decision works',
                style: textTheme.titleMedium?.copyWith(
                  color: LandingColors.headline,
                ),
              ),
              const SizedBox(height: Space.lg),
              for (var i = 0; i < _timeline.length; i++)
                _TimelineRow(
                  title: _timeline[i].$1,
                  subtitle: _timeline[i].$2,
                  isLast: i == _timeline.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        Text(
          'Only simulated or hard-coded data is used in this demo.',
          style: textTheme.bodyMedium?.copyWith(color: LandingColors.body),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.isLast,
  });

  final String title;
  final String subtitle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 16,
              child: Column(
                children: [
                  const SizedBox(height: 5),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: LandingColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: LandingColors.timelineLine,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: LandingColors.headline,
                    ),
                  ),
                  const SizedBox(height: Space.xs / 2),
                  Text(
                    subtitle,
                    style: textTheme.bodyMedium?.copyWith(
                      color: LandingColors.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
