import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../../../data/providers/questionnaire_provider.dart';
import '../new_assessment/leave_assessment_sheet.dart';
import 'description_analyzer.dart';
import 'model_picker_sheet.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({
    super.key,
    required this.assessmentId,
    required this.section,
  });

  final String assessmentId;
  final QuestionSection section;

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _showMissing = false;
  bool _isSaving = false;
  bool _isInitializing = true;
  String? _loadError;
  String? _interpretedCategory;

  bool get _isPartA => widget.section == QuestionSection.a;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void didUpdateWidget(covariant QuestionnaireScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assessmentId != widget.assessmentId ||
        oldWidget.section != widget.section) {
      _showMissing = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _init());
    }
  }

  Future<void> _init() async {
    if (!mounted) return;
    setState(() {
      _isInitializing = true;
      _loadError = null;
    });

    final assessmentProvider = context.read<AssessmentProvider>();
    final questionnaireProvider = context.read<QuestionnaireProvider>();

    final assessment = await assessmentProvider.loadById(widget.assessmentId);
    if (!mounted) return;

    if (assessment == null) {
      setState(() {
        _isInitializing = false;
        _loadError = 'Assessment not found.';
      });
      return;
    }

    questionnaireProvider.initForAssessment(assessment);
    final existingNote = questionnaireProvider.singleValue('b_notes') ?? '';
    if (_notesController.text != existingNote) {
      _notesController.text = existingNote;
    }
    if (existingNote.isNotEmpty && _interpretedCategory == null) {
      _interpretedCategory = analyzeDescriptionMock(existingNote);
    }

    setState(() => _isInitializing = false);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_isPartA) {
      context.go('/assess/new');
    } else {
      context.go('/assess/${widget.assessmentId}/questions/a');
    }
  }

  Future<void> _handleClose() async {
    final saveDraft = await showLeaveAssessmentSheet(context);
    if (!saveDraft || !mounted) return;

    final assessmentProvider = context.read<AssessmentProvider>();
    final questionnaireProvider = context.read<QuestionnaireProvider>();
    await assessmentProvider.saveAnswers(questionnaireProvider.answersList);
    if (mounted) {
      context.go('/assessments');
    }
  }

  Future<void> _onContinue() async {
    if (_isSaving) return;
    final questionnaireProvider = context.read<QuestionnaireProvider>();
    final assessmentProvider = context.read<AssessmentProvider>();

    setState(() => _isSaving = true);
    await assessmentProvider.saveAnswers(questionnaireProvider.answersList);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (assessmentProvider.error != null) {
      AppToast.error(context, assessmentProvider.error!.message);
      return;
    }

    if (_isPartA) {
      context.go('/assess/${widget.assessmentId}/questions/b');
    } else {
      context.go('/assess/${widget.assessmentId}/scan');
    }
  }

  void _onDisabledContinueTap(List<QuestionDef> missing) {
    setState(() => _showMissing = true);
    if (missing.isEmpty) return;
    final names = missing.take(3).map((q) => q.prompt).join(', ');
    final suffix = missing.length > 3 ? ' (+${missing.length - 3} more)' : '';
    AppToast.error(context, 'Please answer: $names$suffix');
  }

  void _applyDemoAnswers() {
    final qp = context.read<QuestionnaireProvider>();
    qp.applyDemoAnswers();
    setState(() => _showMissing = false);
  }

  void _analyseDescription() {
    final result = analyzeDescriptionMock(_notesController.text);
    setState(() => _interpretedCategory = result);
    if (result == null) {
      AppToast.error(context, 'Enter a short description first.');
    }
  }

  static const Map<String, String> _partBTopicByQuestionId = {
    'b_powers_on': 'Power',
    'b_cracks': 'Screen',
    'b_touch': 'Screen',
    'b_display_issues': 'Screen',
    'b_battery': 'Battery and charging',
    'b_charging': 'Battery and charging',
    'b_liquid': 'Battery and charging',
    'b_camera': 'Components',
    'b_speaker': 'Components',
    'b_microphone': 'Components',
    'b_buttons': 'Components',
    'b_biometrics': 'Components',
    'b_sim': 'Components',
    'b_wifi': 'Components',
    'b_body': 'Body',
    'b_notes': 'Body',
  };

  List<_TopicGroup> _groupPartBQuestions(List<QuestionDef> questions) {
    final orderedTopics = <String>[
      'Power',
      'Screen',
      'Battery and charging',
      'Components',
      'Body',
    ];
    final map = <String, List<QuestionDef>>{};
    for (final q in questions) {
      final topic = _partBTopicByQuestionId[q.id] ?? 'Other';
      map.putIfAbsent(topic, () => []).add(q);
    }

    final groups = <_TopicGroup>[];
    for (final topic in orderedTopics) {
      final items = map.remove(topic);
      if (items != null && items.isNotEmpty) {
        groups.add(_TopicGroup(title: topic, questions: items));
      }
    }
    for (final entry in map.entries) {
      groups.add(_TopicGroup(title: entry.key, questions: entry.value));
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final qp = context.watch<QuestionnaireProvider>();

    final sectionQuestions = qp.questionsForSection(widget.section);
    final missing = qp.missingQuestions(widget.section);
    final isValid = missing.isEmpty &&
        !_isInitializing &&
        !qp.isLoading &&
        qp.error == null &&
        _loadError == null &&
        sectionQuestions.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goBack();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            FlowHeader(
              title: _isPartA ? 'Device details' : 'Condition',
              currentStep: 2,
              totalSteps: 7,
              onBack: _goBack,
              onClose: _handleClose,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.screenMargin,
                Space.md,
                Space.screenMargin,
                Space.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    children: [
                      Text(
                        _isPartA ? 'Part 1 of 2' : 'Part 2 of 2',
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Demo shortcut · ',
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                          InkWell(
                            onTap: _applyDemoAnswers,
                            borderRadius: BorderRadius.circular(Radii.pill),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.xs,
                                vertical: Space.xs / 2,
                              ),
                              child: Text(
                                'Use demo answers',
                                style: textTheme.labelLarge?.copyWith(
                                  color: palette.rust,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: LinearProgressIndicator(
                      value: _isPartA ? 0.5 : 1.0,
                      minHeight: Space.xs,
                      backgroundColor: palette.line,
                      valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(
                context,
                qp: qp,
                sectionQuestions: sectionQuestions,
                missing: missing,
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: !isValid && !_isInitializing && !qp.isLoading
                  ? () => _onDisabledContinueTap(missing)
                  : null,
              child: BottomActionBar(
                primaryLabel: 'Continue',
                onPrimary: isValid ? _onContinue : null,
                isPrimaryLoading: _isSaving,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required QuestionnaireProvider qp,
    required List<QuestionDef> sectionQuestions,
    required List<QuestionDef> missing,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (_isInitializing || qp.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final errorMessage = _loadError ?? qp.error?.message;
    if (errorMessage != null) {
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
                errorMessage,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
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

    if (sectionQuestions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.screenMargin),
          child: Text(
            'No questions available for this device type.',
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final missingIds = missing.map((q) => q.id).toSet();

    if (_isPartA) {
      return ListView(
        padding: const EdgeInsets.all(Space.screenMargin),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < sectionQuestions.length; i++) ...[
                  if (i > 0) const SizedBox(height: Space.xl),
                  _buildQuestion(
                    context,
                    qp: qp,
                    question: sectionQuestions[i],
                    isMissing: _showMissing &&
                        missingIds.contains(sectionQuestions[i].id),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    final groups = _groupPartBQuestions(sectionQuestions);
    return ListView.separated(
      padding: const EdgeInsets.all(Space.screenMargin),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.md),
      itemBuilder: (context, index) {
        final group = groups[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.title,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: Space.lg),
              for (var i = 0; i < group.questions.length; i++) ...[
                if (i > 0) const SizedBox(height: Space.xl),
                _buildQuestion(
                  context,
                  qp: qp,
                  question: group.questions[i],
                  isMissing: _showMissing &&
                      missingIds.contains(group.questions[i].id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestion(
    BuildContext context, {
    required QuestionnaireProvider qp,
    required QuestionDef question,
    required bool isMissing,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                question.prompt,
                style: textTheme.titleSmall,
              ),
            ),
            if (isMissing)
              Text(
                'Required',
                style: textTheme.labelMedium?.copyWith(color: palette.bad),
              ),
          ],
        ),
        const SizedBox(height: Space.sm),
        if (question.id == 'a_model')
          _buildModelPicker(context, qp: qp, question: question)
        else if (question.type == QuestionType.single)
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: question.options.map((option) {
              final selected = qp.singleValue(question.id) == option;
              return AppChip(
                label: option,
                selected: selected,
                onTap: () => qp.setAnswer(question.id, option),
              );
            }).toList(growable: false),
          )
        else if (question.type == QuestionType.multi)
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: question.options.map((option) {
              final selected = qp.multiValues(question.id).contains(option);
              return AppChip(
                label: option,
                selected: selected,
                onTap: () => qp.toggleMultiOption(question.id, option),
              );
            }).toList(growable: false),
          )
        else
          _buildFreeText(context, qp: qp, question: question),
      ],
    );
  }

  Widget _buildModelPicker(
    BuildContext context, {
    required QuestionnaireProvider qp,
    required QuestionDef question,
  }) {
    final palette = context.palette;
    final selected = qp.singleValue(question.id);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: ListRow(
        title: selected ?? 'Select model',
        trailing: selected == null
            ? Text(
                'Choose',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: palette.muted),
              )
            : null,
        showChevron: true,
        onTap: () async {
          final picked = await showModelPickerSheet(
            context: context,
            options: question.options,
            selected: selected,
          );
          if (picked != null && mounted) {
            qp.setAnswer(question.id, picked);
          }
        },
      ),
    );
  }

  Widget _buildFreeText(
    BuildContext context, {
    required QuestionnaireProvider qp,
    required QuestionDef question,
  }) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add any extra details (optional)',
            fillColor: palette.bg,
          ),
          onChanged: (value) => qp.setAnswer(question.id, value),
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton.secondary(
              label: 'Analyse description',
              expand: false,
              icon: Symbols.auto_awesome,
              onPressed: _analyseDescription,
            ),
            if (_interpretedCategory != null)
              AppChip(
                label: _interpretedCategory!,
                selected: true,
              ),
          ],
        ),
      ],
    );
  }
}

class _TopicGroup {
  const _TopicGroup({
    required this.title,
    required this.questions,
  });

  final String title;
  final List<QuestionDef> questions;
}
