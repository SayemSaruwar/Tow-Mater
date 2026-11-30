enum HandlerType {
  repair('Repair'),
  buy('Buy'),
  scrap('Scrap');

  const HandlerType(this.label);

  final String label;
}

class Handler {
  const Handler({
    required this.id,
    required this.name,
    required this.type,
    required this.distanceKm,
    required this.casesDone,
    required this.verified,
    required this.specialty,
    required this.turnaround,
  });

  final String id;
  final String name;
  final HandlerType type;
  final double distanceKm;
  final int casesDone;
  final bool verified;
  final String specialty;
  final String turnaround;

  Handler copyWith({
    String? id,
    String? name,
    HandlerType? type,
    double? distanceKm,
    int? casesDone,
    bool? verified,
    String? specialty,
    String? turnaround,
  }) {
    return Handler(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      distanceKm: distanceKm ?? this.distanceKm,
      casesDone: casesDone ?? this.casesDone,
      verified: verified ?? this.verified,
      specialty: specialty ?? this.specialty,
      turnaround: turnaround ?? this.turnaround,
    );
  }
}
