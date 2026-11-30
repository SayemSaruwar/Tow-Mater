enum RouteType {
  repairThenSell('Repair, then sell'),
  sellAsIs('Sell as-is'),
  scrap('Scrap for materials');

  const RouteType(this.label);

  final String label;
}

class SalvagePart {
  const SalvagePart({
    required this.name,
    required this.minBdt,
    required this.maxBdt,
  });

  final String name;
  final int minBdt;
  final int maxBdt;

  SalvagePart copyWith({
    String? name,
    int? minBdt,
    int? maxBdt,
  }) {
    return SalvagePart(
      name: name ?? this.name,
      minBdt: minBdt ?? this.minBdt,
      maxBdt: maxBdt ?? this.maxBdt,
    );
  }
}

class VerdictOption {
  const VerdictOption({
    required this.routeType,
    required this.minBdt,
    required this.maxBdt,
    required this.confidence,
    required this.recommended,
    required this.description,
    this.parts = const [],
  });

  final RouteType routeType;
  final int minBdt;
  final int maxBdt;
  final double confidence;
  final bool recommended;
  final String description;
  final List<SalvagePart> parts;

  VerdictOption copyWith({
    RouteType? routeType,
    int? minBdt,
    int? maxBdt,
    double? confidence,
    bool? recommended,
    String? description,
    List<SalvagePart>? parts,
  }) {
    return VerdictOption(
      routeType: routeType ?? this.routeType,
      minBdt: minBdt ?? this.minBdt,
      maxBdt: maxBdt ?? this.maxBdt,
      confidence: confidence ?? this.confidence,
      recommended: recommended ?? this.recommended,
      description: description ?? this.description,
      parts: parts ?? this.parts,
    );
  }
}

class Verdict {
  const Verdict({
    required this.options,
    required this.uncertaintyNote,
    required this.conditionScore,
    required this.conditionSummary,
    this.recommendedExplanation = '',
    this.selectedRoute,
  });

  final List<VerdictOption> options;
  final String uncertaintyNote;
  final int conditionScore;
  final String conditionSummary;
  final String recommendedExplanation;
  final RouteType? selectedRoute;

  VerdictOption get recommendedOption => options.firstWhere(
        (o) => o.recommended,
        orElse: () => options.first,
      );

  Verdict copyWith({
    List<VerdictOption>? options,
    String? uncertaintyNote,
    int? conditionScore,
    String? conditionSummary,
    String? recommendedExplanation,
    RouteType? selectedRoute,
  }) {
    return Verdict(
      options: options ?? this.options,
      uncertaintyNote: uncertaintyNote ?? this.uncertaintyNote,
      conditionScore: conditionScore ?? this.conditionScore,
      conditionSummary: conditionSummary ?? this.conditionSummary,
      recommendedExplanation:
          recommendedExplanation ?? this.recommendedExplanation,
      selectedRoute: selectedRoute ?? this.selectedRoute,
    );
  }
}
