import '../../core/config/app_config.dart';
import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../../core/utils/money.dart';
import '../seed/seed_data.dart';

class ImpactStats {
  const ImpactStats({
    required this.assessmentsCount,
    required this.recoveredBdt,
    required this.divertedKg,
  });

  final int assessmentsCount;
  final int recoveredBdt;
  final double divertedKg;
}

abstract class AssessmentRepository {
  Future<List<Assessment>> list();
  Future<Assessment?> getById(String id);
  Future<Assessment> startNew(DeviceType deviceType, String pickupArea);
  Future<Assessment> saveAnswers(String id, List<QuestionAnswer> answers);
  Future<Assessment> attachPhotos(String id, int count);
  Future<Assessment> chooseLabelMatch(
    String id, {
    required bool useLabelMatch,
    String? labelModelName,
    String? labelModelNumber,
  });
  Future<Assessment> chooseModel(
    String id, {
    required String modelName,
    String? modelNumber,
  });
  Stream<int> runAssessment(String id);
  Future<Assessment> chooseRoute(String id, RouteType route);
  Future<Assessment> completeReport(String id);
  Future<Assessment> publish(String id);
  Future<Assessment> closeWithoutHandover(String id);
  Future<Assessment> reopen(String id);
  Future<Assessment> prepareRefreshValuation(String id);
  Future<Assessment> markRecovered(String id, {required Offer offer});
  Future<void> delete(String id);
  ImpactStats impactStats();
  void reset();
}

class MockAssessmentRepository implements AssessmentRepository {
  MockAssessmentRepository({
    this.stepDelay = const Duration(milliseconds: 700),
    this.failNextAssessment = false,
  }) {
    reset();
  }

  final Duration stepDelay;

  /// Internal debug flag that makes [runAssessment] fail once so the error
  /// state and Retry flow can be tested. Off by default.
  bool failNextAssessment;
  late List<Assessment> _items;

  @override
  void reset() {
    final now = DateTime.now();
    _items = [
      SeedData.demoAssessment.copyWith(
        assessedAt: now.subtract(const Duration(hours: 2)),
        validUntil: now.add(AppConfig.assessmentValidity),
      ),
      SeedData.expiredClosedAssessment,
      ...SeedData.pastAssessments,
    ];
  }

  @override
  Future<List<Assessment>> list() async => List.unmodifiable(_items);

  @override
  Future<Assessment?> getById(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Assessment> startNew(DeviceType deviceType, String pickupArea) async {
    if (pickupArea.trim().isEmpty) {
      throw const Failure.validation('Pickup area is required.');
    }
    final existingIndex =
        _items.indexWhere((a) => a.id == SeedData.demoAssessment.id);
    final created = SeedData.demoAssessment.copyWith(
      deviceType: deviceType,
      pickupArea: pickupArea,
      photoCount: 0,
      answers: const [],
      status: AssessmentStatus.draft,
      currentStep: 1,
      published: false,
      closedWithoutHandover: false,
      hasVisibleDamage: true,
    );
    if (existingIndex >= 0) {
      _items[existingIndex] = created;
    } else {
      _items.insert(0, created);
    }
    return created;
  }

  @override
  Future<Assessment> saveAnswers(
    String id,
    List<QuestionAnswer> answers,
  ) async {
    final index = _indexOf(id);
    final updated = _items[index].copyWith(
      answers: List.unmodifiable(answers),
      currentStep: 2,
      hasVisibleDamage: deriveHasVisibleDamage(answers),
    );
    _items[index] = updated;
    return updated;
  }

  /// Derives whether the device has visible damage from screen, body, and liquid
  /// answers so the Scan flow can skip the Damage photo step when unnecessary.
  static bool deriveHasVisibleDamage(List<QuestionAnswer> answers) {
    final byId = {for (final a in answers) a.questionId: a.value};

    final cracks = byId['b_cracks'];
    if (cracks is String && cracks != 'None') return true;

    final body = byId['b_body'];
    if (body is List && body.any((item) => item != 'Clean')) return true;

    final liquid = byId['b_liquid'];
    if (liquid is String && liquid != 'Never') return true;

    return false;
  }

  @override
  Future<Assessment> attachPhotos(String id, int count) async {
    if (count < 0) {
      throw const Failure.validation('Photo count cannot be negative.');
    }
    final index = _indexOf(id);
    final updated = _items[index].copyWith(
      photoCount: count,
      currentStep: 3,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> chooseLabelMatch(
    String id, {
    required bool useLabelMatch,
    String? labelModelName,
    String? labelModelNumber,
  }) async {
    final index = _indexOf(id);
    final current = _items[index];
    final updated = current.copyWith(
      labelMatchChoice: useLabelMatch ? 'label' : 'user',
      deviceName: useLabelMatch && labelModelName != null
          ? labelModelName
          : current.deviceName,
      modelNumber: useLabelMatch && labelModelNumber != null
          ? labelModelNumber
          : current.modelNumber,
    );
    _items[index] = updated;
    return updated;
  }

  /// Mock model override: updates the Model finding to [EvidenceSource.youReported]
  /// and keeps the seeded verdict numbers unchanged for the demo.
  @override
  Future<Assessment> chooseModel(
    String id, {
    required String modelName,
    String? modelNumber,
  }) async {
    final index = _indexOf(id);
    final current = _items[index];
    final updatedFindings = current.findings.map((f) {
      if (f.id != 'f_model') return f;
      return f.copyWith(
        title: modelName,
        detailNote: 'Your choice, selected by you',
        status: FindingStatus.reported,
        source: EvidenceSource.youReported,
      );
    }).toList(growable: false);

    final updated = current.copyWith(
      deviceName: modelName,
      modelNumber: modelNumber ?? 'N/A',
      labelMatchChoice: 'user',
      findings: updatedFindings,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Stream<int> runAssessment(String id) async* {
    final index = _indexOf(id);
    _items[index] = _items[index].copyWith(
      status: AssessmentStatus.processing,
      currentStep: 4,
    );

    if (failNextAssessment) {
      failNextAssessment = false;
      await Future<void>.delayed(stepDelay);
      throw const Failure.unknown('Something went wrong');
    }

    for (var i = 0; i < SeedData.processingSteps.length; i++) {
      await Future<void>.delayed(stepDelay);
      yield i + 1;
    }

    final now = DateTime.now();
    _items[index] = _items[index].copyWith(
      findings: SeedData.demoFindings,
      verdict: SeedData.demoVerdict,
      status: AssessmentStatus.reviewRequired,
      currentStep: 5,
      assessedAt: now,
      validUntil: now.add(AppConfig.assessmentValidity),
    );
  }

  @override
  Future<Assessment> chooseRoute(String id, RouteType route) async {
    final index = _indexOf(id);
    final current = _items[index];
    final verdict = (current.verdict ?? SeedData.demoVerdict).copyWith(
      selectedRoute: route,
    );
    final updated = current.copyWith(
      verdict: verdict,
      currentStep: 6,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> completeReport(String id) async {
    final index = _indexOf(id);
    final current = _items[index];
    final verdict = current.verdict ?? SeedData.demoVerdict;
    final selectedRoute =
        verdict.selectedRoute ?? verdict.recommendedOption.routeType;
    final chosen = verdict.options.firstWhere(
      (o) => o.routeType == selectedRoute,
      orElse: () => verdict.recommendedOption,
    );
    final updated = current.copyWith(
      status: AssessmentStatus.completed,
      currentStep: 7,
      outcomeText:
          '${chosen.routeType.label} · ${formatTakaRange(chosen.minBdt, chosen.maxBdt)}',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> publish(String id) async {
    final index = _indexOf(id);
    final current = _items[index];
    final updated = current.copyWith(
      published: true,
      status: AssessmentStatus.completed,
      currentStep: 7,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> closeWithoutHandover(String id) async {
    final index = _indexOf(id);
    final current = _items[index];
    final verdict = current.verdict ?? SeedData.demoVerdict;
    final selectedRoute =
        verdict.selectedRoute ?? verdict.recommendedOption.routeType;
    final chosen = verdict.options.firstWhere(
      (o) => o.routeType == selectedRoute,
      orElse: () => verdict.recommendedOption,
    );
    final updated = current.copyWith(
      published: false,
      closedWithoutHandover: true,
      status: AssessmentStatus.completed,
      currentStep: 7,
      outcomeText: current.outcomeText ??
          '${chosen.routeType.label} · ${formatTakaRange(chosen.minBdt, chosen.maxBdt)}',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> reopen(String id) async {
    final index = _indexOf(id);
    final current = _items[index];
    if (current.isExpired) {
      throw const Failure.validation(
        'Valuation expired. Refresh to continue.',
      );
    }
    final updated = current.copyWith(
      published: true,
      closedWithoutHandover: false,
      status: AssessmentStatus.reviewRequired,
      currentStep: 7,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> prepareRefreshValuation(String id) async {
    final index = _indexOf(id);
    final current = _items[index];
    final updated = current.copyWith(
      closedWithoutHandover: false,
      published: false,
      status: AssessmentStatus.processing,
      currentStep: 4,
      version: current.version + 1,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<Assessment> markRecovered(String id, {required Offer offer}) async {
    final index = _indexOf(id);
    final current = _items[index];
    final prefix = switch (offer.kind) {
      OfferKind.repairQuote => 'Repaired and sold',
      OfferKind.buyAsIs => 'Sold as-is',
      OfferKind.scrap => 'Scrapped',
    };
    final updated = current.copyWith(
      published: true,
      status: AssessmentStatus.completed,
      currentStep: 7,
      recoveredBdt: offer.netToUserBdt,
      outcomeText: '$prefix ${formatTaka(offer.netToUserBdt)}',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    _indexOf(id);
    _items.removeWhere((a) => a.id == id);
  }

  @override
  ImpactStats impactStats() {
    final recovered = _items
        .where(
          (a) =>
              a.status == AssessmentStatus.completed && a.recoveredBdt != null,
        )
        .toList(growable: false);
    final totalBdt = recovered.fold<int>(
      0,
      (sum, a) => sum + (a.recoveredBdt ?? 0),
    );
    return ImpactStats(
      assessmentsCount: recovered.length,
      recoveredBdt: totalBdt,
      divertedKg: double.parse((recovered.length * 0.4).toStringAsFixed(1)),
    );
  }

  int _indexOf(String id) {
    final index = _items.indexWhere((a) => a.id == id);
    if (index < 0) {
      throw Failure.notFound('Assessment $id not found.');
    }
    return index;
  }
}
