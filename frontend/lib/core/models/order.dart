import 'handler.dart';
import 'offer.dart';

enum OrderStep {
  offerAccepted('Offer accepted'),
  handoverScheduled('Handover scheduled'),
  deviceHandedOver('Device handed over'),
  repairVerified('Repair verified'),
  deviceSold('Device sold'),
  // Taken from the project brief's transaction lifecycle (not in the Figma).
  receivedAndInspected('Received and inspected'),
  recovered('Recovered');

  const OrderStep(this.label);

  final String label;
}

class Order {
  const Order({
    required this.id,
    required this.handler,
    required this.offer,
    required this.pickupWindow,
    required this.currentStep,
    this.acknowledged = false,
  });

  final String id;
  final Handler handler;
  final Offer offer;
  final String pickupWindow;
  final OrderStep currentStep;
  final bool acknowledged;

  /// Ordered lifecycle steps for this order's offer type.
  /// Repair orders use 6 steps; buyer and recycler offers use 5 steps taken
  /// from the project brief's transaction lifecycle (not in the Figma).
  List<OrderStep> get timelineSteps {
    if (offer.kind == OfferKind.repairQuote) {
      return const [
        OrderStep.offerAccepted,
        OrderStep.handoverScheduled,
        OrderStep.deviceHandedOver,
        OrderStep.repairVerified,
        OrderStep.deviceSold,
        OrderStep.recovered,
      ];
    }
    return const [
      OrderStep.offerAccepted,
      OrderStep.handoverScheduled,
      OrderStep.deviceHandedOver,
      OrderStep.receivedAndInspected,
      OrderStep.recovered,
    ];
  }

  Order copyWith({
    String? id,
    Handler? handler,
    Offer? offer,
    String? pickupWindow,
    OrderStep? currentStep,
    bool? acknowledged,
  }) {
    return Order(
      id: id ?? this.id,
      handler: handler ?? this.handler,
      offer: offer ?? this.offer,
      pickupWindow: pickupWindow ?? this.pickupWindow,
      currentStep: currentStep ?? this.currentStep,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }
}
