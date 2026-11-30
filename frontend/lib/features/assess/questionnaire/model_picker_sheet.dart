import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';

Future<String?> showModelPickerSheet({
  required BuildContext context,
  required List<String> options,
  String? selected,
}) {
  return AppBottomSheet.show<String>(
    context: context,
    title: 'Choose model',
    builder: (sheetContext) => _ModelPickerContent(
      options: options,
      selected: selected,
    ),
  );
}

class _ModelPickerContent extends StatefulWidget {
  const _ModelPickerContent({
    required this.options,
    this.selected,
  });

  final List<String> options;
  final String? selected;

  @override
  State<_ModelPickerContent> createState() => _ModelPickerContentState();
}

class _ModelPickerContentState extends State<_ModelPickerContent> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final normalized = _query.trim().toLowerCase();
    final filtered = widget.options.where((option) {
      if (normalized.isEmpty) return true;
      if (option == 'Not sure') return true;
      return option.toLowerCase().contains(normalized);
    }).toList(growable: false);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.55,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search phone model',
              prefixIcon: Icon(Symbols.search, size: Sizes.icon),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: Space.md),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final option = filtered[index];
                final isSelected = option == widget.selected;
                return ListRow(
                  title: option,
                  trailing: isSelected
                      ? Icon(
                          Symbols.check,
                          size: Sizes.icon,
                          color: palette.rust,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(option),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
