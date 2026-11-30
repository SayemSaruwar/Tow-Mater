import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../new_assessment/leave_assessment_sheet.dart';
import 'mock_label_reader.dart';
import 'sample_phone_painter.dart';

class _CapturedShot {
  const _CapturedShot({
    this.bytes,
    this.isSample = false,
  });

  final Uint8List? bytes;
  final bool isSample;
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.assessmentId,
    this.scanDelay = const Duration(milliseconds: 800),
  });

  final String assessmentId;
  final Duration scanDelay;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final Map<ScanShotKind, _CapturedShot> _shots = {};

  int _currentIndex = 0;
  ScanShotKind? _scanningShot;
  LabelReadResult? _labelResult;
  bool _isSaving = false;
  bool _isLoadingAssessment = true;
  String? _loadError;

  ScanShotKind get _currentShot => ScanShotKind.values[_currentIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    if (!mounted) return;
    setState(() {
      _isLoadingAssessment = true;
      _loadError = null;
    });

    final assessmentProvider = context.read<AssessmentProvider>();
    final assessment = await assessmentProvider.loadById(widget.assessmentId);
    if (!mounted) return;

    if (assessment == null) {
      setState(() {
        _isLoadingAssessment = false;
        _loadError = 'Assessment not found.';
      });
      return;
    }

    setState(() => _isLoadingAssessment = false);
  }

  bool _isShotDone(ScanShotKind shot, Assessment? assessment) {
    if (shot == ScanShotKind.damage &&
        assessment != null &&
        !assessment.hasVisibleDamage) {
      return true;
    }
    return _shots.containsKey(shot);
  }

  bool _allDone(Assessment? assessment) {
    if (assessment == null) return false;
    return ScanShotKind.values.every((s) => _isShotDone(s, assessment));
  }

  int _capturedPhotoCount() => _shots.length;

  String? _userReportedModel(Assessment? assessment) {
    if (assessment == null) return null;
    for (final ans in assessment.answers) {
      if (ans.questionId == 'a_model' && ans.value is String) {
        return ans.value as String;
      }
    }
    return null;
  }

  bool _hasModelMismatch(Assessment? assessment) {
    final label = _labelResult;
    final userModel = _userReportedModel(assessment);
    if (label == null || userModel == null || userModel.isEmpty) return false;
    return userModel != label.modelName;
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_scanningShot != null) return;
    try {
      final file = await _picker.pickImage(source: source);
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await _completeCapture(_currentShot, _CapturedShot(bytes: bytes));
    } catch (_) {
      if (!mounted) return;
      AppToast.error(
        context,
        'Camera or gallery unavailable here. Try "Use sample photo".',
      );
    }
  }

  Future<void> _useSamplePhoto() async {
    if (_scanningShot != null) return;
    await _completeCapture(_currentShot, const _CapturedShot(isSample: true));
  }

  Future<void> _completeCapture(
    ScanShotKind shot,
    _CapturedShot captured,
  ) async {
    final assessment = context.read<AssessmentProvider>().active;
    setState(() => _scanningShot = shot);

    await Future<void>.delayed(widget.scanDelay);
    if (!mounted) return;

    setState(() {
      _scanningShot = null;
      _shots[shot] = captured;
      if (shot == ScanShotKind.label) {
        _labelResult = MockLabelReader.readLabel();
      }
    });

    // Brief pause so the user sees "<Shot> captured" before advancing.
    final shouldPauseOnLabelMismatch =
        shot == ScanShotKind.label && _hasModelMismatch(assessment);
    if (!shouldPauseOnLabelMismatch &&
        _currentIndex < ScanShotKind.values.length - 1) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() => _currentIndex++);
    }
  }

  void _useDemoPhotos() {
    if (_scanningShot != null) return;
    final assessment = context.read<AssessmentProvider>().active;
    setState(() {
      for (final shot in ScanShotKind.values) {
        if (shot == ScanShotKind.damage &&
            assessment != null &&
            !assessment.hasVisibleDamage) {
          continue;
        }
        _shots[shot] = const _CapturedShot(isSample: true);
      }
      _labelResult = MockLabelReader.readLabel();
    });
  }

  Future<void> _confirmRetakeAll() async {
    final confirmed = await AppBottomSheet.show<bool>(
      context: context,
      title: 'Retake all photos?',
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        final textTheme = Theme.of(sheetContext).textTheme;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'This clears all captured photos so you can start over.',
              style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: Space.xl),
            AppButton.primary(
              label: 'Retake all',
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: Space.md),
            AppButton.secondary(
              label: 'Cancel',
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _shots.clear();
        _labelResult = null;
        _currentIndex = 0;
      });
    }
  }

  void _handleBack() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    } else {
      context.go('/assess/${widget.assessmentId}/questions/b');
    }
  }

  Future<void> _handleClose() async {
    final saveDraft = await showLeaveAssessmentSheet(context);
    if (!saveDraft || !mounted) return;

    await context.read<AssessmentProvider>().attachPhotos(
          _capturedPhotoCount(),
        );
    if (mounted) {
      context.go('/assessments');
    }
  }

  Future<void> _onContinue() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final assessmentProvider = context.read<AssessmentProvider>();
    await assessmentProvider.attachPhotos(_capturedPhotoCount());
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (assessmentProvider.error != null) {
      AppToast.error(context, assessmentProvider.error!.message);
      return;
    }

    context.go('/assess/${widget.assessmentId}/assessing');
  }

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>().active;
    final allDone = _allDone(assessment);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: 'Scan',
              currentStep: 3,
              totalSteps: 7,
              onBack: _handleBack,
              onClose: _handleClose,
            ),
            Expanded(
              child: _buildBody(context, assessment),
            ),
            BottomActionBar(
              primaryLabel: 'Continue',
              onPrimary: allDone ? _onContinue : null,
              isPrimaryLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Assessment? assessment) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (_isLoadingAssessment) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null || assessment == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.error_outline,
                size: Sizes.icon * 1.5,
                color: palette.bad,
              ),
              const SizedBox(height: Space.md),
              Text(
                _loadError ?? 'Assessment not found.',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.lg),
              AppButton.secondary(
                label: 'Retry',
                expand: false,
                onPressed: _init,
              ),
            ],
          ),
        ),
      );
    }

    final shot = _currentShot;
    final isDamageSkipped =
        shot == ScanShotKind.damage && !assessment.hasVisibleDamage;
    final captured = _shots[shot];
    final isScanning = _scanningShot == shot;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShotTabRow(
            currentIndex: _currentIndex,
            isDone: (s) => _isShotDone(s, assessment),
            onSelect: (index) => setState(() => _currentIndex = index),
          ),
          const SizedBox(height: Space.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${shot.title} · ${_currentIndex + 1} of ${ScanShotKind.values.length}',
                  style: textTheme.titleLarge,
                ),
              ),
              AppButton.text(
                label: 'Use demo photos',
                onPressed: _useDemoPhotos,
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            shot.instruction,
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: Space.lg),
          _buildCaptureArea(
            context,
            shot: shot,
            isDamageSkipped: isDamageSkipped,
            isScanning: isScanning,
            captured: captured,
          ),
          if (shot == ScanShotKind.label &&
              captured != null &&
              _labelResult != null) ...[
            const SizedBox(height: Space.md),
            _buildLabelResultCard(context, assessment, _labelResult!),
          ],
          if (!isDamageSkipped) ...[
            const SizedBox(height: Space.lg),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: 'Camera',
                    icon: Symbols.photo_camera,
                    onPressed: isScanning
                        ? null
                        : () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Gallery',
                    icon: Symbols.photo_library,
                    onPressed: isScanning
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Space.sm,
                children: [
                  AppButton.text(
                    label: 'Use sample photo',
                    onPressed: isScanning ? null : _useSamplePhoto,
                  ),
                  if (_shots.isNotEmpty)
                    AppButton.text(
                      label: 'Retake all',
                      onPressed: isScanning ? null : _confirmRetakeAll,
                    ),
                ],
              ),
            ),
          ] else if (_shots.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.text(
                label: 'Retake all',
                onPressed: _confirmRetakeAll,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCaptureArea(
    BuildContext context, {
    required ScanShotKind shot,
    required bool isDamageSkipped,
    required bool isScanning,
    required _CapturedShot? captured,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (isDamageSkipped) {
      return AppCard(
        child: SizedBox(
          height: 220,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusCircle(status: FindingStatus.ok),
                const SizedBox(height: Space.md),
                Text(
                  'Damage is internal. No photo needed for this step',
                  style: textTheme.titleSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isScanning) {
      return AppCard(
        child: SizedBox(
          height: 220,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: palette.rust),
                const SizedBox(height: Space.md),
                Text(
                  'Scanning ${shot.title.toLowerCase()}…',
                  style: textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (captured != null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusCircle(status: FindingStatus.ok),
                const SizedBox(width: Space.sm),
                Text(
                  '${shot.title} captured',
                  style: textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.thumbnail),
              child: SizedBox(
                height: 172,
                width: double.infinity,
                child: captured.bytes != null
                    ? Image.memory(captured.bytes!, fit: BoxFit.cover)
                    : SamplePhonePreview(shot: shot),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: CustomPaint(
          painter: _ViewfinderGuidePainter(
            guideColor: palette.rust.withValues(alpha: 0.7),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Symbols.center_focus_strong,
                  size: Sizes.icon * 1.5,
                  color: palette.muted,
                ),
                const SizedBox(height: Space.sm),
                Text(
                  'Align ${shot.title.toLowerCase()} inside the frame',
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabelResultCard(
    BuildContext context,
    Assessment assessment,
    LabelReadResult result,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final mismatch = _hasModelMismatch(assessment);
    final choice = assessment.labelMatchChoice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusCircle(status: FindingStatus.ok),
                  const SizedBox(width: Space.sm),
                  Text('Label captured', style: textTheme.titleSmall),
                ],
              ),
              const SizedBox(height: Space.sm),
              Text(
                'Model number read from the label',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.xs),
              Text(
                'Possible match: ${result.modelName}',
                style: textTheme.titleMedium,
              ),
              Text(
                result.modelNumber,
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
        if (mismatch) ...[
          const SizedBox(height: Space.md),
          AppCard(
            color: palette.rustTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your questionnaire says ${_userReportedModel(assessment)}, '
                  'but the label looks like ${result.modelName}.',
                  style: textTheme.bodyMedium?.copyWith(color: palette.ink),
                ),
                const SizedBox(height: Space.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        label: 'Keep my answer',
                        onPressed: () => context
                            .read<AssessmentProvider>()
                            .chooseLabelMatch(useLabelMatch: false),
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: AppButton.primary(
                        label: 'Use label match',
                        onPressed: () => context
                            .read<AssessmentProvider>()
                            .chooseLabelMatch(
                              useLabelMatch: true,
                              labelModelName: result.modelName,
                              labelModelNumber: result.modelNumber,
                            ),
                      ),
                    ),
                  ],
                ),
                if (choice != null) ...[
                  const SizedBox(height: Space.sm),
                  Text(
                    choice == 'label'
                        ? 'Saved: using label match (${result.modelName})'
                        : 'Saved: keeping your answer (${_userReportedModel(assessment)})',
                    style: textTheme.labelMedium?.copyWith(color: palette.rustDark),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ShotTabRow extends StatelessWidget {
  const _ShotTabRow({
    required this.currentIndex,
    required this.isDone,
    required this.onSelect,
  });

  final int currentIndex;
  final bool Function(ScanShotKind) isDone;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < ScanShotKind.values.length; i++) ...[
            if (i > 0) const SizedBox(width: Space.sm),
            Builder(
              builder: (context) {
                final shot = ScanShotKind.values[i];
                final current = i == currentIndex;
                final done = isDone(shot);

                final bgColor = current
                    ? palette.rustTint
                    : palette.card;
                final borderColor = current
                    ? palette.rust
                    : done
                        ? palette.ok
                        : palette.line;
                final textColor = current
                    ? palette.rust
                    : done
                        ? palette.ok
                        : palette.muted;

                return Material(
                  color: bgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    side: BorderSide(color: borderColor),
                  ),
                  child: InkWell(
                    onTap: () => onSelect(i),
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (done) ...[
                            Icon(
                              Symbols.check,
                              size: 16,
                              color: current ? palette.rust : palette.ok,
                            ),
                            const SizedBox(width: Space.xs),
                          ],
                          Text(
                            shot.title,
                            style: textTheme.labelLarge?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ViewfinderGuidePainter extends CustomPainter {
  const _ViewfinderGuidePainter({required this.guideColor});

  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const inset = 16.0;
    const corner = 22.0;
    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    // Top-left
    canvas.drawLine(Offset(left, top + corner), Offset(left, top), paint);
    canvas.drawLine(Offset(left, top), Offset(left + corner, top), paint);
    // Top-right
    canvas.drawLine(Offset(right - corner, top), Offset(right, top), paint);
    canvas.drawLine(Offset(right, top), Offset(right, top + corner), paint);
    // Bottom-left
    canvas.drawLine(Offset(left, bottom - corner), Offset(left, bottom), paint);
    canvas.drawLine(Offset(left, bottom), Offset(left + corner, bottom), paint);
    // Bottom-right
    canvas.drawLine(Offset(right - corner, bottom), Offset(right, bottom), paint);
    canvas.drawLine(Offset(right, bottom), Offset(right, bottom - corner), paint);
  }

  @override
  bool shouldRepaint(covariant _ViewfinderGuidePainter oldDelegate) =>
      oldDelegate.guideColor != guideColor;
}
