import '../../core/models/models.dart';
import '../seed/seed_data.dart';

abstract class OrderRepository {
  Future<Order?> current();
  Future<Order> advance();
  Future<Order> createFromOffer({
    required Handler handler,
    required Offer offer,
    required String pickupWindow,
  });
  void reset();
}

class MockOrderRepository implements OrderRepository {
  MockOrderRepository() {
    reset();
  }

  Order? _current;

  @override
  void reset() {
    _current = SeedData.demoOrder;
  }

  @override
  Future<Order?> current() async => _current;

  @override
  Future<Order> advance() async {
    final order = _current ?? SeedData.demoOrder;
    final steps = OrderStep.values;
    final nextIndex = (order.currentStep.index + 1).clamp(0, steps.length - 1);
    _current = order.copyWith(currentStep: steps[nextIndex]);
    return _current!;
  }

  @override
  Future<Order> createFromOffer({
    required Handler handler,
    required Offer offer,
    required String pickupWindow,
  }) async {
    _current = Order(
      id: SeedData.demoAssessment.id,
      handler: handler,
      offer: offer,
      pickupWindow: pickupWindow,
      currentStep: OrderStep.offerAccepted,
    );
    return _current!;
  }
}
