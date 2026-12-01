import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider(this._repository);

  final OrderRepository _repository;

  Order? _order;
  bool _isLoading = false;
  Failure? _error;

  Order? get order => _order;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _order == null;
  Failure? get error => _error;

  bool isAcknowledged(String orderId) => _repository.isAcknowledged(orderId);

  Order? confirmedOrderFor(String assessmentId) =>
      _repository.confirmedOrderFor(assessmentId);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _order = await _repository.current();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createFromOffer({
    required Handler handler,
    required Offer offer,
    required String pickupWindow,
  }) async {
    _error = null;
    try {
      _order = await _repository.createFromOffer(
        handler: handler,
        offer: offer,
        pickupWindow: pickupWindow,
      );
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> advance() async {
    _error = null;
    try {
      _order = await _repository.advance();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> acknowledge(String id) async {
    _error = null;
    try {
      _order = await _repository.acknowledge(id);
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  void reset() {
    _repository.reset();
    load();
  }
}
