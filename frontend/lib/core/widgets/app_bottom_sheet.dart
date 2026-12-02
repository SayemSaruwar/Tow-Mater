import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? title,
    bool isScrollControlled = true,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: isScrollControlled,
      backgroundColor: palette.card,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: Space.screenMargin,
            right: Space.screenMargin,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + Space.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: textTheme.titleLarge),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      tooltip: 'Close',
                      icon: Icon(
                        Symbols.close,
                        size: Sizes.icon,
                        color: palette.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Space.md),
              ],
              builder(sheetContext),
            ],
          ),
        ),
      ),
    );
  }
}
