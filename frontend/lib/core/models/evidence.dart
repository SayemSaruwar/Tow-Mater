/// Exactly six evidence labels. Do not add more (design rule).
enum EvidenceSource {
  observed('Observed'),
  aiIdentified('AI identified'),
  youReported('You reported'),
  modelEstimate('Model estimate'),
  uncertain('Uncertain'),
  marketReference('Market reference');

  const EvidenceSource(this.label);
  final String label;
}

/// Status circles: ✓ ok, ! warn, × bad, ? unknown, i user reported.
enum FindingStatus { ok, warn, bad, unknown, reported }
