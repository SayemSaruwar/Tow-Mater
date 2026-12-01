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
  Future<Order> acknowledge(String id);
  bool isAcknowledged(String id);
  Order? confirmedOrderFor(String assessmentId);
  void reset();
}

class MockOrderRepository implements OrderRepository {
  MockOrderRepository() {
    reset();
  }

  Order? _current;
  final Set<String> _confirmedOrderIds = {};
  final Set<String> _acknowledgedOrderIds = {};

  @override
  void reset() {
    _current = SeedData.demoOrder;
    _confirmedOrderIds.clear();
    _acknowledgedOrderIds.clear();
  }

  @override
  Future<Order?> current() async => _current;

  @override
  Future<Order> advance() async {
    final order = _current ?? SeedData.demoOrder;
    final steps = order.timelineSteps;
    final currentIdx = steps.indexOf(order.currentStep);
    final nextIndex = currentIdx < 0
        ? 0
        : (currentIdx + 1).clamp(0, steps.length - 1);
    _current = order.copyWith(currentStep: steps[nextIndex]);
    return _current!;
  }

  @override
  Future<Order> createFromOffer({
    required Handler handler,
    required Offer offer,
    required String pickupWindow,
  }) async {
    final orderId = SeedData.demoAssessment.id;
    _confirmedOrderIds.add(orderId);
    _acknowledgedOrderIds.remove(orderId);
    _current = Order(
      id: orderId,
      handler: handler,
      offer: offer,
      pickupWindow: pickupWindow,
      currentStep: OrderStep.handoverScheduled,
    );
    return _current!;
  }

  @override
  Future<Order> acknowledge(String id) async {
    _acknowledgedOrderIds.add(id);
    if (_current?.id == id) {
      _current = _current!.copyWith(acknowledged: true);
      return _current!;
    }
    return (_current ?? SeedData.demoOrder).copyWith(acknowledged: true);
  }

  @override
  bool isAcknowledged(String id) =>
      _acknowledgedOrderIds.contains(id) ||
      (_current?.id == id && (_current?.acknowledged ?? false));

  @override
  Order? confirmedOrderFor(String assessmentId) {
    if (!_confirmedOrderIds.contains(assessmentId)) return null;
    if (_current?.id == assessmentId) return _current;
    return null;
  }
}
