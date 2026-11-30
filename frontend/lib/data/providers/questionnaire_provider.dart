import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/questionnaire_repository.dart';

class QuestionnaireProvider extends ChangeNotifier {
  QuestionnaireProvider(this._repository);

  final QuestionnaireRepository _repository;

  List<QuestionDef> _questions = const [];
  final Map<String, QuestionAnswer> _answers = {};
  String? _activeAssessmentId;
  bool _isLoading = false;
  Failure? _error;

  List<QuestionDef> get questions => _questions;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _questions.isEmpty;
  Failure? get error => _error;
  String? get activeAssessmentId => _activeAssessmentId;

  List<QuestionDef> questionsForSection(QuestionSection section) =>
      _questions.where((q) => q.section == section).toList(growable: false);

  List<QuestionAnswer> get answersList =>
      List.unmodifiable(_answers.values.toList());

  QuestionAnswer? answerFor(String questionId) => _answers[questionId];

  String? singleValue(String questionId) {
    final val = _answers[questionId]?.value;
    return val is String ? val : null;
  }

  List<String> multiValues(String questionId) {
    final val = _answers[questionId]?.value;
    if (val is List<String>) return val;
    if (val is List) return val.map((e) => e.toString()).toList();
    return const [];
  }

  void loadFor(DeviceType type) {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _questions = _repository.questionsFor(type);
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void initForAssessment(Assessment assessment, {bool forceRestore = false}) {
    if (_activeAssessmentId != assessment.id || forceRestore) {
      _activeAssessmentId = assessment.id;
      _answers.clear();
      for (final ans in assessment.answers) {
        _answers[ans.questionId] = ans.copyWith(
          source: EvidenceSource.youReported,
        );
      }
    }
    loadFor(assessment.deviceType);
  }

  void setAnswer(String questionId, Object value) {
    if (value is String && value.trim().isEmpty) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = QuestionAnswer(
        questionId: questionId,
        value: value,
        source: EvidenceSource.youReported,
      );
    }
    notifyListeners();
  }

  void toggleMultiOption(String questionId, String option) {
    final current = List<String>.from(multiValues(questionId));
    const exclusiveOptions = {'None', 'Clean'};

    if (current.contains(option)) {
      current.remove(option);
    } else {
      if (exclusiveOptions.contains(option)) {
        current
          ..clear()
          ..add(option);
      } else {
        current.removeWhere(exclusiveOptions.contains);
        current.add(option);
      }
    }

    if (current.isEmpty) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = QuestionAnswer(
        questionId: questionId,
        value: List<String>.unmodifiable(current),
        source: EvidenceSource.youReported,
      );
    }
    notifyListeners();
  }

  bool isOptional(QuestionDef question) {
    return question.type == QuestionType.text ||
        question.prompt.toLowerCase().contains('(optional)');
  }

  bool isAnswered(QuestionDef question) {
    final ans = _answers[question.id];
    if (ans == null) return false;
    final val = ans.value;
    if (val is String) return val.trim().isNotEmpty;
    if (val is List) return val.isNotEmpty;
    return true;
  }

  List<QuestionDef> missingQuestions(QuestionSection section) {
    return questionsForSection(section)
        .where((q) => !isOptional(q) && !isAnswered(q))
        .toList(growable: false);
  }

  bool isSectionValid(QuestionSection section) =>
      missingQuestions(section).isEmpty;

  /// Demo shortcut: populates the Samsung Galaxy A13 demo answers across both
  /// Part A and Part B so the entire questionnaire is valid and complete.
  void applyDemoAnswers() {
    const demoValues = <String, Object>{
      // Part A
      'a_brand': 'Samsung',
      'a_model': 'Samsung Galaxy A13',
      'a_storage_ram': '64 GB / 4 GB',
      'a_age': '2–4 years',
      'a_accessories': <String>['None'],
      'a_warranty': 'No',
      'a_previous_repairs': <String>['None'],
      // Part B
      'b_powers_on': 'Yes',
      'b_cracks': 'Severe',
      'b_touch': 'Partly',
      'b_display_issues': <String>['None'],
      'b_battery': 'Drains fast',
      'b_charging': 'Slow',
      'b_liquid': 'Never',
      'b_camera': 'Working',
      'b_speaker': 'Working',
      'b_microphone': 'Working',
      'b_buttons': 'Working',
      'b_biometrics': 'Working',
      'b_sim': 'Working',
      'b_wifi': 'Working',
      'b_body': <String>['Dents'],
    };

    for (final entry in demoValues.entries) {
      _answers[entry.key] = QuestionAnswer(
        questionId: entry.key,
        value: entry.value,
        source: EvidenceSource.youReported,
      );
    }
    notifyListeners();
  }

  void clear() {
    _activeAssessmentId = null;
    _answers.clear();
    notifyListeners();
  }
}
