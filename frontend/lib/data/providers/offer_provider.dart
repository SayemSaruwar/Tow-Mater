import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/offer_repository.dart';

class OfferProvider extends ChangeNotifier {
  OfferProvider(this._repository);

  final OfferRepository _repository;

  List<Offer> _offers = const [];
  Offer? _accepted;
  bool _isLoading = false;
  Failure? _error;
  StreamSubscription<List<Offer>>? _sub;

  List<Offer> get offers => _offers;
  Offer? get accepted => _accepted;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _offers.isEmpty;
  Failure? get error => _error;

  void watchOffers(String assessmentId) {
    _sub?.cancel();
    _offers = const [];
    _isLoading = true;
    _error = null;
    notifyListeners();

    _sub = _repository.offersFor(assessmentId).listen(
      (list) {
        _offers = list;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e is Failure ? e : Failure.unknown(e.toString());
        _isLoading = false;
        notifyListeners();
      },
      onDone: () {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> accept(Offer offer) async {
    _error = null;
    try {
      _accepted = await _repository.accept(offer);
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  void reset() {
    _sub?.cancel();
    _repository.reset();
    _offers = const [];
    _accepted = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
