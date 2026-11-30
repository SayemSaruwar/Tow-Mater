import '../../core/models/models.dart';
import '../seed/seed_data.dart';

abstract class QuestionnaireRepository {
  List<QuestionDef> questionsFor(DeviceType type);
}

class MockQuestionnaireRepository implements QuestionnaireRepository {
  @override
  List<QuestionDef> questionsFor(DeviceType type) {
    if (type == DeviceType.phone) {
      return List.unmodifiable(SeedData.phoneQuestions);
    }
    return const [];
  }
}
