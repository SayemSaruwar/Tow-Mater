import 'handler.dart';
import 'offer.dart';

enum OrderStep {
  offerAccepted('Offer accepted'),
  handoverScheduled('Handover scheduled'),
  deviceHandedOver('Device handed over'),
  repairVerified('Repair verified'),
  deviceSold('Device sold'),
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
  });

  final String id;
  final Handler handler;
  final Offer offer;
  final String pickupWindow;
  final OrderStep currentStep;

  Order copyWith({
    String? id,
    Handler? handler,
    Offer? offer,
    String? pickupWindow,
    OrderStep? currentStep,
  }) {
    return Order(
      id: id ?? this.id,
      handler: handler ?? this.handler,
      offer: offer ?? this.offer,
      pickupWindow: pickupWindow ?? this.pickupWindow,
      currentStep: currentStep ?? this.currentStep,
    );
  }
}
