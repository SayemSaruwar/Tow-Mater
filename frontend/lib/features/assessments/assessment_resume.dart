import '../../core/models/assessment.dart';

String resumeRouteForAssessment(Assessment assessment) {
  switch (assessment.currentStep) {
    case <= 1:
      return '/assess/${assessment.id}/questions/a';
    case 2:
      return '/assess/${assessment.id}/questions/b';
    case 3:
      return '/assess/${assessment.id}/scan';
    case 4:
      return '/assess/${assessment.id}/assessing';
    case 5:
      return '/assess/${assessment.id}/diagnosis';
    case 6:
      return '/assess/${assessment.id}/verdict';
    default:
      return assessment.published
          ? '/assess/${assessment.id}/offers'
          : '/assess/${assessment.id}/report';
  }
}
