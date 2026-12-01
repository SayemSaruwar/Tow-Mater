import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../seed/seed_data.dart';

abstract class MarketplaceRepository {
  Future<List<MarketplaceCase>> openCases();
  Future<MarketplaceCase?> getById(String caseId);
  Future<void> submitBid(String caseId, int amountBdt);
  int? submittedBidFor(String caseId);
  void reset();
}

class MockMarketplaceRepository implements MarketplaceRepository {
  final Map<String, int> _bids = {};

  @override
  Future<List<MarketplaceCase>> openCases() async =>
      List.unmodifiable(SeedData.marketplaceCases);

  @override
  Future<MarketplaceCase?> getById(String caseId) async {
    for (final c in SeedData.marketplaceCases) {
      if (c.id == caseId) return c;
    }
    return null;
  }

  @override
  Future<void> submitBid(String caseId, int amountBdt) async {
    final exists = SeedData.marketplaceCases.any((c) => c.id == caseId);
    if (!exists) {
      throw Failure.notFound('Marketplace case $caseId not found.');
    }
    if (amountBdt <= 0) {
      throw const Failure.validation('Offer amount must be greater than zero.');
    }
    _bids[caseId] = amountBdt;
  }

  @override
  int? submittedBidFor(String caseId) => _bids[caseId];

  @override
  void reset() {
    _bids.clear();
  }
}
