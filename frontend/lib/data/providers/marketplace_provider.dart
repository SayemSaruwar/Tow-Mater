import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/marketplace_repository.dart';

class MarketplaceProvider extends ChangeNotifier {
  MarketplaceProvider(this._repository);

  final MarketplaceRepository _repository;

  List<MarketplaceCase> _cases = const [];
  bool _isLoading = false;
  Failure? _error;

  List<MarketplaceCase> get cases => _cases;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _cases.isEmpty;
  Failure? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _cases = await _repository.openCases();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitBid(String caseId, int amountBdt) async {
    _error = null;
    try {
      await _repository.submitBid(caseId, amountBdt);
      notifyListeners();
      return true;
    } on Failure catch (e) {
      _error = e;
      notifyListeners();
      return false;
    } catch (e) {
      _error = Failure.unknown(e.toString());
      notifyListeners();
      return false;
    }
  }

  int? submittedBidFor(String caseId) => _repository.submittedBidFor(caseId);

  MarketplaceCase? byId(String caseId) {
    for (final c in _cases) {
      if (c.id == caseId) return c;
    }
    return null;
  }

  Future<MarketplaceCase?> loadById(String caseId) async {
    final existing = byId(caseId);
    if (existing != null) return existing;
    return _repository.getById(caseId);
  }

  void reset() {
    _repository.reset();
    load();
  }
}
