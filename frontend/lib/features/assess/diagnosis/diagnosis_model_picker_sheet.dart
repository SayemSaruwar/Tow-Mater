import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/models/evidence.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';

class DiagnosisModelOption {
  const DiagnosisModelOption({
    required this.name,
    this.modelNumber,
  });

  final String name;
  final String? modelNumber;
}

/// Seeded model choices for the Diagnosis model-picker sheet.
/// Mock only: numbers and candidates stay seeded for the Round 1 demo.
const List<DiagnosisModelOption> diagnosisModelOptions = [
  DiagnosisModelOption(name: 'Samsung Galaxy A13', modelNumber: 'SM-A135F'),
  DiagnosisModelOption(name: 'Samsung Galaxy A12'),
  DiagnosisModelOption(name: 'Samsung Galaxy A23'),
  DiagnosisModelOption(name: 'Redmi Note 10'),
  DiagnosisModelOption(name: 'iPhone 11'),
];

Future<bool?> showWhyWeThinkSoSheet(BuildContext context) {
  return AppBottomSheet.show<bool>(
    context: context,
    title: 'Why we think so',
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final textTheme = Theme.of(sheetContext).textTheme;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ListRow(
            leading: StatusCircle(status: FindingStatus.ok),
            title: 'Model number read from the label',
            subtitle: 'SM-A135F · 94%',
            padding: EdgeInsets.symmetric(vertical: Space.sm),
          ),
          const Divider(),
          const ListRow(
            leading: StatusCircle(status: FindingStatus.ok),
            title: 'Samsung logo on the back panel',
            subtitle: 'Brand matches',
            padding: EdgeInsets.symmetric(vertical: Space.sm),
          ),
          const Divider(),
          const ListRow(
            leading: StatusCircle(status: FindingStatus.ok),
            title: 'Camera layout matches the A13',
            subtitle: '87%',
            padding: EdgeInsets.symmetric(vertical: Space.sm),
          ),
          const SizedBox(height: Space.md),
          AppCard(
            color: palette.bg,
            padding: const EdgeInsets.all(Space.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('Overall match', style: textTheme.titleSmall),
                ),
                const SizedBox(width: Space.sm),
                Text(
                  '91% match',
                  style: textTheme.titleSmall?.copyWith(color: palette.ok),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),
          AppButton.secondary(
            label: 'Choose a different model',
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
        ],
      );
    },
  );
}

Future<DiagnosisModelOption?> showDiagnosisModelPickerSheet({
  required BuildContext context,
  required String currentModel,
}) {
  return AppBottomSheet.show<DiagnosisModelOption>(
    context: context,
    title: 'Choose your model',
    builder: (sheetContext) => _DiagnosisModelPickerContent(
      initialSelection: currentModel,
    ),
  );
}

class _DiagnosisModelPickerContent extends StatefulWidget {
  const _DiagnosisModelPickerContent({required this.initialSelection});

  final String initialSelection;

  @override
  State<_DiagnosisModelPickerContent> createState() =>
      _DiagnosisModelPickerContentState();
}

class _DiagnosisModelPickerContentState
    extends State<_DiagnosisModelPickerContent> {
  String _query = '';
  late String _selectedName = widget.initialSelection;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final normalized = _query.trim().toLowerCase();
    final filtered = diagnosisModelOptions.where((opt) {
      if (normalized.isEmpty) return true;
      return opt.name.toLowerCase().contains(normalized) ||
          (opt.modelNumber?.toLowerCase().contains(normalized) ?? false);
    }).toList(growable: false);

    final selectedOption = diagnosisModelOptions.firstWhere(
      (o) => o.name == _selectedName,
      orElse: () => DiagnosisModelOption(name: _selectedName),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.65,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final option = filtered[index];
                final isSelected = option.name == _selectedName;
                return ListRow(
                  title: option.name,
                  subtitle: option.modelNumber,
                  trailing: isSelected
                      ? Icon(
                          Symbols.check,
                          size: Sizes.icon,
                          color: palette.rust,
                        )
                      : null,
                  onTap: () => setState(() => _selectedName = option.name),
                );
              },
            ),
          ),
          const SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Cancel',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: AppButton.primary(
                  label: 'Confirm',
                  onPressed: () => Navigator.of(context).pop(selectedOption),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
