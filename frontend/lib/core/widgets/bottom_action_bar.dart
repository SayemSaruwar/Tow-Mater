import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.isPrimaryLoading = false,
    this.secondaryLabel,
    this.onSecondary,
    this.primaryFlex = 2,
    this.secondaryFlex = 1,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool isPrimaryLoading;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final int primaryFlex;
  final int secondaryFlex;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bg,
        border: Border(top: BorderSide(color: palette.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.screenMargin,
            vertical: Space.md,
          ),
          child: Row(
            children: [
              if (secondaryLabel != null) ...[
                Expanded(
                  flex: secondaryFlex,
                  child: AppButton.secondary(
                    label: secondaryLabel!,
                    onPressed: onSecondary,
                  ),
                ),
                const SizedBox(width: Space.md),
              ],
              Expanded(
                flex: primaryFlex,
                child: AppButton.primary(
                  label: primaryLabel,
                  onPressed: onPrimary,
                  isLoading: isPrimaryLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
