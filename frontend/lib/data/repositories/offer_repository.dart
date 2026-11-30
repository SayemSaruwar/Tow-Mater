import '../../core/models/models.dart';
import '../seed/seed_data.dart';

abstract class OfferRepository {
  Stream<List<Offer>> offersFor(String assessmentId);
  Future<Offer> accept(Offer offer);
  void reset();
}

class MockOfferRepository implements OfferRepository {
  MockOfferRepository({
    this.arrivalInterval = const Duration(milliseconds: 1200),
  });

  final Duration arrivalInterval;
  Offer? _acceptedOffer;

  Offer? get acceptedOffer => _acceptedOffer;

  @override
  Stream<List<Offer>> offersFor(String assessmentId) async* {
    final all = SeedData.demoOffers;
    for (var i = 1; i <= all.length; i++) {
      await Future<void>.delayed(arrivalInterval);
      yield List.unmodifiable(all.sublist(0, i));
    }
  }

  @override
  Future<Offer> accept(Offer offer) async {
    _acceptedOffer = offer;
    return offer;
  }

  @override
  void reset() {
    _acceptedOffer = null;
  }
}
