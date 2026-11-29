import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

enum AppButtonVariant { primary, secondary, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.icon,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.expand = true,
    this.icon,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.expand = true,
    this.icon,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.expand = false,
    this.icon,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final child = isLoading
        ? SizedBox(
            width: Space.xl,
            height: Space.xl,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == AppButtonVariant.primary
                    ? Colors.white
                    : palette.rust,
              ),
            ),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: Sizes.icon),
                const SizedBox(width: Space.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final minSize = expand
        ? const Size.fromHeight(Sizes.buttonHeight)
        : const Size(0, Sizes.buttonHeight);

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.button),
    );

    switch (variant) {
      case AppButtonVariant.primary:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(minSize),
            shape: WidgetStatePropertyAll(shape),
            textStyle: WidgetStatePropertyAll(textTheme.titleSmall),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return Colors.white.withValues(alpha: 0.7);
              }
              return Colors.white;
            }),
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return palette.rust.withValues(alpha: 0.35);
              }
              if (states.contains(WidgetState.pressed)) {
                return palette.rustDark;
              }
              return palette.rust;
            }),
            overlayColor: WidgetStatePropertyAll(
              palette.rustDark.withValues(alpha: 0.2),
            ),
          ),
          child: child,
        );
      case AppButtonVariant.secondary:
        return OutlinedButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(minSize),
            shape: WidgetStatePropertyAll(shape),
            textStyle: WidgetStatePropertyAll(textTheme.titleSmall),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return palette.muted;
              }
              return palette.rust;
            }),
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return palette.rustTint;
              }
              return Colors.transparent;
            }),
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(color: palette.line);
              }
              return BorderSide(color: palette.rust);
            }),
          ),
          child: child,
        );
      case AppButtonVariant.text:
        return TextButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(minSize),
            shape: WidgetStatePropertyAll(shape),
            textStyle: WidgetStatePropertyAll(textTheme.titleSmall),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return palette.muted;
              }
              if (states.contains(WidgetState.pressed)) {
                return palette.rustDark;
              }
              return palette.rust;
            }),
          ),
          child: child,
        );
    }
  }
}
