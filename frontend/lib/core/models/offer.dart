enum OfferKind {
  repairQuote('Repair quote'),
  buyAsIs('Buy as-is'),
  scrap('Scrap recovery');

  const OfferKind(this.label);

  final String label;
}

class Offer {
  const Offer({
    required this.handlerId,
    required this.kind,
    required this.amountBdt,
    required this.netToUserBdt,
    required this.label,
  });

  final String handlerId;
  final OfferKind kind;
  final int amountBdt;
  final int netToUserBdt;
  final String label;

  Offer copyWith({
    String? handlerId,
    OfferKind? kind,
    int? amountBdt,
    int? netToUserBdt,
    String? label,
  }) {
    return Offer(
      handlerId: handlerId ?? this.handlerId,
      kind: kind ?? this.kind,
      amountBdt: amountBdt ?? this.amountBdt,
      netToUserBdt: netToUserBdt ?? this.netToUserBdt,
      label: label ?? this.label,
    );
  }
}
