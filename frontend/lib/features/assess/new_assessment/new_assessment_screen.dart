import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/device_type.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../../../data/providers/profile_provider.dart';
import '../../../data/providers/questionnaire_provider.dart';
import '../../../data/seed/seed_data.dart';
import 'leave_assessment_sheet.dart';

class NewAssessmentScreen extends StatefulWidget {
  const NewAssessmentScreen({
    super.key,
    this.initialType,
  });

  final DeviceType? initialType;

  @override
  State<NewAssessmentScreen> createState() => _NewAssessmentScreenState();
}

class _NewAssessmentScreenState extends State<NewAssessmentScreen> {
  late DeviceType _selectedType;
  late String _pickupArea;
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? DeviceType.phone;
    _pickupArea = SeedData.pickupAreas.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final area = context.read<ProfileProvider>().pickupArea;
        if (area != _pickupArea) {
          setState(() => _pickupArea = area);
        }
      } catch (_) {
        // ProfileProvider may not be provided in isolated tests.
      }
    });
  }

  bool get _isPhone => _selectedType == DeviceType.phone;

  IconData _iconFor(DeviceType type) {
    switch (type) {
      case DeviceType.phone:
        return Symbols.smartphone;
      case DeviceType.laptop:
        return Symbols.laptop_mac;
      case DeviceType.tablet:
        return Symbols.tablet_mac;
      case DeviceType.appliance:
        return Symbols.kitchen;
    }
  }

  Future<void> _handleLeave() async {
    final saveDraft = await showLeaveAssessmentSheet(context);
    if (!saveDraft || !mounted) return;

    if (_isPhone) {
      final assessmentProvider = context.read<AssessmentProvider>();
      await assessmentProvider.startNew(_selectedType, _pickupArea);
    }
    if (mounted) {
      context.go('/assessments');
    }
  }

  Future<void> _pickArea() async {
    final chosen = await AppBottomSheet.show<String>(
      context: context,
      title: 'Pickup area',
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: SeedData.pickupAreas.map((area) {
            final selected = area == _pickupArea;
            return ListRow(
              title: area,
              trailing: selected
                  ? Icon(
                      Symbols.check,
                      size: Sizes.icon,
                      color: palette.rust,
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(area),
            );
          }).toList(growable: false),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _pickupArea = chosen);
    }
  }

  Future<void> _onContinue() async {
    if (!_isPhone || _isStarting) return;
    setState(() => _isStarting = true);

    final assessmentProvider = context.read<AssessmentProvider>();
    final questionnaireProvider = context.read<QuestionnaireProvider>();
    await assessmentProvider.startNew(_selectedType, _pickupArea);

    if (!mounted) return;
    setState(() => _isStarting = false);

    final error = assessmentProvider.error;
    if (error != null) {
      AppToast.error(context, error.message);
      return;
    }

    final created = assessmentProvider.active;
    if (created == null) return;

    questionnaireProvider.clear();
    context.go('/assess/${created.id}/questions/a');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleLeave();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: 'New assessment',
              currentStep: 1,
              totalSteps: 7,
              onClose: _handleLeave,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.screenMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What type of device?',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      'Then tell us about it.',
                      style: textTheme.bodyLarge?.copyWith(color: palette.muted),
                    ),
                    const SizedBox(height: Space.xl),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: Space.md,
                      mainAxisSpacing: Space.md,
                      childAspectRatio: 0.95,
                      children: DeviceType.values.map((type) {
                        final selected = type == _selectedType;
                        return AppCard(
                          color: selected ? palette.rustTint : palette.card,
                          onTap: () => setState(() => _selectedType = type),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _iconFor(type),
                                size: Sizes.icon,
                                color: selected ? palette.rust : palette.ink,
                              ),
                              const SizedBox(height: Space.md),
                              Text(
                                type.label,
                                style: textTheme.titleMedium?.copyWith(
                                  color: selected ? palette.rust : palette.ink,
                                ),
                              ),
                              const SizedBox(height: Space.xs),
                              Text(
                                type.subtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: palette.muted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      }).toList(growable: false),
                    ),
                    if (!_isPhone) ...[
                      const SizedBox(height: Space.md),
                      AppCard(
                        color: palette.rustTint,
                        padding: const EdgeInsets.all(Space.md),
                        child: Row(
                          children: [
                            Icon(
                              Symbols.info,
                              size: Sizes.icon,
                              color: palette.rust,
                            ),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Text(
                                'Only phone assessments are built in this demo',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: palette.rustDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.xl),
                    Text('Pickup area', style: textTheme.titleSmall),
                    const SizedBox(height: Space.sm),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: ListRow(
                        leading: Icon(
                          Symbols.location_on,
                          size: Sizes.icon,
                          color: palette.muted,
                        ),
                        title: _pickupArea,
                        showChevron: true,
                        onTap: _pickArea,
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    Text(
                      'Handlers see the area only. Your exact address stays private until you accept an offer.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              primaryLabel: 'Continue',
              onPrimary: _isPhone ? _onContinue : null,
              isPrimaryLoading: _isStarting,
            ),
          ],
        ),
      ),
    );
  }
}
