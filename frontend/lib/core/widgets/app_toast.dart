import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class AppToast {
  static void success(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Symbols.check,
      iconColor: context.palette.ok,
    );
  }

  static void error(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Symbols.close,
      iconColor: context.palette.bad,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color iconColor,
  }) {
    final textTheme = Theme.of(context).textTheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, size: Sizes.icon, color: iconColor),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyLarge?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
