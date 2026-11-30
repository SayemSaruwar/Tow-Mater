import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';

enum ScanShotKind {
  front(
    title: 'Front',
    instruction: 'Fill the frame with the front of the phone, screen facing you',
  ),
  back(
    title: 'Back',
    instruction: 'Fill the frame with the back of the phone, camera facing you',
  ),
  side(
    title: 'Side',
    instruction: 'Hold the phone at an angle to show the frame and buttons',
  ),
  label(
    title: 'Label',
    instruction: 'Fill the frame with the model label on the back',
  ),
  damage(
    title: 'Damage',
    instruction: 'Get close to any cracks, dents or water marks',
  );

  const ScanShotKind({
    required this.title,
    required this.instruction,
  });

  final String title;
  final String instruction;
}

/// Simple CustomPaint phone silhouette with a small "Sample" tag.
class SamplePhonePreview extends StatelessWidget {
  const SamplePhonePreview({
    super.key,
    required this.shot,
    this.compact = false,
  });

  final ScanShotKind shot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _PhoneSilhouettePainter(
            shot: shot,
            strokeColor: palette.ink.withValues(alpha: 0.55),
            fillColor: palette.bg,
            accentColor: palette.rust,
          ),
        ),
        Positioned(
          top: compact ? Space.xs : Space.sm,
          right: compact ? Space.xs : Space.sm,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xs / 2,
            ),
            decoration: BoxDecoration(
              color: palette.hero,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              'Sample',
              style: (compact ? textTheme.labelSmall : textTheme.labelMedium)
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneSilhouettePainter extends CustomPainter {
  const _PhoneSilhouettePainter({
    required this.shot,
    required this.strokeColor,
    required this.fillColor,
    required this.accentColor,
  });

  final ScanShotKind shot;
  final Color strokeColor;
  final Color fillColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final w = shot == ScanShotKind.side ? size.width * 0.16 : size.width * 0.42;
    final h = size.height * 0.72;
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, w, h),
      Radius.circular(shot == ScanShotKind.side ? 6 : 14),
    );

    canvas.drawRRect(rect, fill);
    canvas.drawRRect(rect, stroke);

    switch (shot) {
      case ScanShotKind.front:
        final screen = RRect.fromRectAndRadius(
          Rect.fromLTWH(left + 6, top + 10, w - 12, h - 20),
          const Radius.circular(8),
        );
        canvas.drawRRect(screen, stroke);
        break;
      case ScanShotKind.back:
        canvas.drawCircle(Offset(left + 16, top + 18), 5, stroke);
        canvas.drawCircle(Offset(left + 16, top + 32), 5, stroke);
        break;
      case ScanShotKind.side:
        canvas.drawLine(
          Offset(left + w, top + h * 0.28),
          Offset(left + w, top + h * 0.42),
          stroke..strokeWidth = 3,
        );
        break;
      case ScanShotKind.label:
        final labelRect = Rect.fromLTWH(
          left + w * 0.18,
          top + h * 0.58,
          w * 0.64,
          h * 0.18,
        );
        canvas.drawRect(
          labelRect,
          Paint()
            ..color = accentColor.withValues(alpha: 0.25)
            ..style = PaintingStyle.fill,
        );
        canvas.drawRect(labelRect, stroke);
        break;
      case ScanShotKind.damage:
        final crackPaint = Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawLine(
          Offset(left + w * 0.25, top + h * 0.22),
          Offset(left + w * 0.72, top + h * 0.48),
          crackPaint,
        );
        canvas.drawLine(
          Offset(left + w * 0.5, top + h * 0.35),
          Offset(left + w * 0.32, top + h * 0.6),
          crackPaint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PhoneSilhouettePainter oldDelegate) =>
      oldDelegate.shot != shot ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.accentColor != accentColor;
}
