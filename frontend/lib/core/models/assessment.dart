import 'device_type.dart';
import 'evidence.dart';
import 'finding.dart';
import 'verdict_option.dart';

enum AssessmentStatus { draft, processing, reviewRequired, completed }

class QuestionAnswer {
  const QuestionAnswer({
    required this.questionId,
    required this.value,
    this.source = EvidenceSource.youReported,
  });

  final String questionId;
  final Object value;
  final EvidenceSource source;

  QuestionAnswer copyWith({
    String? questionId,
    Object? value,
    EvidenceSource? source,
  }) {
    return QuestionAnswer(
      questionId: questionId ?? this.questionId,
      value: value ?? this.value,
      source: source ?? this.source,
    );
  }
}

class Assessment {
  const Assessment({
    required this.id,
    required this.deviceType,
    required this.deviceName,
    required this.modelNumber,
    required this.pickupArea,
    required this.photoCount,
    this.answers = const [],
    this.findings = const [],
    this.verdict,
    required this.status,
    this.currentStep = 1,
    this.outcomeText,
    this.recoveredBdt,
    this.published = false,
    this.closedWithoutHandover = false,
    this.hasVisibleDamage = true,
    this.labelMatchChoice,
    this.assessedAt,
    this.validUntil,
    this.version = 1,
  });

  final String id;
  final DeviceType deviceType;
  final String deviceName;
  final String modelNumber;
  final String pickupArea;
  final int photoCount;
  final List<QuestionAnswer> answers;
  final List<Finding> findings;
  final Verdict? verdict;
  final AssessmentStatus status;
  final int currentStep;
  final String? outcomeText;
  final int? recoveredBdt;
  final bool published;
  final bool closedWithoutHandover;
  final bool hasVisibleDamage;
  final String? labelMatchChoice;
  final DateTime? assessedAt;
  final DateTime? validUntil;
  final int version;

  bool get isClosedOrRecovered => closedWithoutHandover || recoveredBdt != null;

  bool get isExpired =>
      validUntil != null && DateTime.now().isAfter(validUntil!);

  Assessment copyWith({
    String? id,
    DeviceType? deviceType,
    String? deviceName,
    String? modelNumber,
    String? pickupArea,
    int? photoCount,
    List<QuestionAnswer>? answers,
    List<Finding>? findings,
    Verdict? verdict,
    AssessmentStatus? status,
    int? currentStep,
    String? outcomeText,
    int? recoveredBdt,
    bool? published,
    bool? closedWithoutHandover,
    bool? hasVisibleDamage,
    String? labelMatchChoice,
    DateTime? assessedAt,
    DateTime? validUntil,
    int? version,
  }) {
    return Assessment(
      id: id ?? this.id,
      deviceType: deviceType ?? this.deviceType,
      deviceName: deviceName ?? this.deviceName,
      modelNumber: modelNumber ?? this.modelNumber,
      pickupArea: pickupArea ?? this.pickupArea,
      photoCount: photoCount ?? this.photoCount,
      answers: answers ?? this.answers,
      findings: findings ?? this.findings,
      verdict: verdict ?? this.verdict,
      status: status ?? this.status,
      currentStep: currentStep ?? this.currentStep,
      outcomeText: outcomeText ?? this.outcomeText,
      recoveredBdt: recoveredBdt ?? this.recoveredBdt,
      published: published ?? this.published,
      closedWithoutHandover:
          closedWithoutHandover ?? this.closedWithoutHandover,
      hasVisibleDamage: hasVisibleDamage ?? this.hasVisibleDamage,
      labelMatchChoice: labelMatchChoice ?? this.labelMatchChoice,
      assessedAt: assessedAt ?? this.assessedAt,
      validUntil: validUntil ?? this.validUntil,
      version: version ?? this.version,
    );
  }
}
