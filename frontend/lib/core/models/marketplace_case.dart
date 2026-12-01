import 'assessment.dart';
import 'device_type.dart';
import 'finding.dart';

class MarketplaceCase {
  const MarketplaceCase({
    required this.id,
    required this.deviceName,
    required this.condition,
    required this.area,
    required this.distanceKm,
    required this.expectedBdt,
    required this.type,
    required this.assessmentId,
    required this.assessmentVersion,
    required this.findings,
  })  : assert(
          assessmentId != '',
          'MarketplaceCase requires a non-empty assessmentId.',
        ),
        assert(
          assessmentVersion >= 1,
          'MarketplaceCase requires assessmentVersion >= 1.',
        );

  factory MarketplaceCase.fromAssessment({
    required String id,
    required Assessment assessment,
    required String condition,
    required double distanceKm,
    required int expectedBdt,
  }) {
    if (assessment.findings.isEmpty) {
      throw ArgumentError(
        'Cannot create a MarketplaceCase from an assessment without findings.',
      );
    }
    return MarketplaceCase(
      id: id,
      deviceName: assessment.deviceName,
      condition: condition,
      area: assessment.pickupArea,
      distanceKm: distanceKm,
      expectedBdt: expectedBdt,
      type: assessment.deviceType,
      assessmentId: assessment.id,
      assessmentVersion: assessment.version,
      findings: List.unmodifiable(assessment.findings),
    );
  }

  final String id;
  final String deviceName;
  final String condition;
  final String area;
  final double distanceKm;
  final int expectedBdt;
  final DeviceType type;
  final String assessmentId;
  final int assessmentVersion;
  final List<Finding> findings;

  MarketplaceCase copyWith({
    String? id,
    String? deviceName,
    String? condition,
    String? area,
    double? distanceKm,
    int? expectedBdt,
    DeviceType? type,
    String? assessmentId,
    int? assessmentVersion,
    List<Finding>? findings,
  }) {
    return MarketplaceCase(
      id: id ?? this.id,
      deviceName: deviceName ?? this.deviceName,
      condition: condition ?? this.condition,
      area: area ?? this.area,
      distanceKm: distanceKm ?? this.distanceKm,
      expectedBdt: expectedBdt ?? this.expectedBdt,
      type: type ?? this.type,
      assessmentId: assessmentId ?? this.assessmentId,
      assessmentVersion: assessmentVersion ?? this.assessmentVersion,
      findings: findings ?? this.findings,
    );
  }
}
