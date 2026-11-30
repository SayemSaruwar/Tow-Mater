import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/core/config/app_config.dart';
import 'package:frontend/core/failure.dart';
import 'package:frontend/core/models/models.dart';
import 'package:frontend/core/utils/money.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:frontend/data/seed/seed_data.dart';

void main() {
  group('SeedData & Mock repositories', () {
    test('recommended verdict is repairThenSell ৳5,200 – ৳7,300', () {
      const verdict = SeedData.demoVerdict;
      final recommended = verdict.recommendedOption;

      expect(recommended.routeType, RouteType.repairThenSell);
      expect(recommended.minBdt, 5200);
      expect(recommended.maxBdt, 7300);
      expect(
        formatTakaRange(recommended.minBdt, recommended.maxBdt),
        '৳5,200 – ৳7,300',
      );
      expect(verdict.conditionScore, 52);
      expect(verdict.options.length, 3);
    });

    test('4 offers arrive in order via MockOfferRepository', () async {
      final repo = MockOfferRepository(arrivalInterval: Duration.zero);
      final emissions = await repo.offersFor('TM-1043').toList();

      expect(emissions.length, 4);
      expect(emissions[0].length, 1);
      expect(emissions[3].length, 4);
      expect(emissions.last[0].handlerId, 'h_dhaka_repair');
      expect(emissions.last[0].amountBdt, 1700);
      expect(emissions.last[0].netToUserBdt, 6500);
      expect(emissions.last[1].handlerId, 'h_mirpur_traders');
      expect(emissions.last[2].handlerId, 'h_dhaka_market');
      expect(emissions.last[3].handlerId, 'h_formal_ewaste');
      expect(emissions.last[3].amountBdt, 380);
    });

    test('order advances through all 6 steps and stops at recovered', () async {
      final repo = MockOrderRepository();
      var order = await repo.current();
      expect(order?.currentStep, OrderStep.offerAccepted);

      final expected = [
        OrderStep.handoverScheduled,
        OrderStep.deviceHandedOver,
        OrderStep.repairVerified,
        OrderStep.deviceSold,
        OrderStep.recovered,
      ];

      for (final step in expected) {
        order = await repo.advance();
        expect(order.currentStep, step);
      }

      // Calling advance again stays at recovered.
      order = await repo.advance();
      expect(order.currentStep, OrderStep.recovered);
    });

    test('questionnaire returns questions for phone only', () {
      final repo = MockQuestionnaireRepository();
      expect(repo.questionsFor(DeviceType.phone), isNotEmpty);
      expect(repo.questionsFor(DeviceType.laptop), isEmpty);
      expect(repo.questionsFor(DeviceType.tablet), isEmpty);
      expect(repo.questionsFor(DeviceType.appliance), isEmpty);
    });

    test('assessment runAssessment streams 5 steps and populates verdict', () async {
      final repo = MockAssessmentRepository(stepDelay: Duration.zero);
      final draft = await repo.startNew(DeviceType.phone, 'Mirpur North');
      expect(draft.status, AssessmentStatus.draft);

      final steps = await repo.runAssessment(draft.id).toList();
      expect(steps, [1, 2, 3, 4, 5]);

      final updated = await repo.getById(draft.id);
      expect(updated?.status, AssessmentStatus.reviewRequired);
      expect(updated?.findings.length, 7);
      expect(updated?.verdict?.recommendedOption.routeType, RouteType.repairThenSell);
    });

    test('resetDemo restores all mock repositories', () async {
      final assessments = MockAssessmentRepository(stepDelay: Duration.zero);
      final offers = MockOfferRepository(arrivalInterval: Duration.zero);
      final orders = MockOrderRepository();
      final marketplace = MockMarketplaceRepository();

      await assessments.publish('TM-1043');
      await offers.accept(SeedData.demoOffers.first);
      await orders.advance();
      await marketplace.submitBid('TM-1044', 17000);

      resetDemo(
        assessments: assessments,
        offers: offers,
        orders: orders,
        marketplace: marketplace,
      );

      expect((await assessments.getById('TM-1043'))?.published, isFalse);
      expect(offers.acceptedOffer, isNull);
      expect((await orders.current())?.currentStep, OrderStep.offerAccepted);
      expect(marketplace.submittedBidFor('TM-1044'), isNull);
    });

    test('AppConfig defaults to mock mode and Assessment has version 1', () {
      expect(AppConfig.apiBaseUrl, isEmpty);
      expect(AppConfig.isMockMode, isTrue);
      expect(SeedData.demoAssessment.version, 1);
      expect(SeedData.demoAssessment.copyWith(version: 2).version, 2);
    });

    test('repositories throw Failure and notifiers expose error state', () async {
      final repo = MockMarketplaceRepository();
      final provider = MarketplaceProvider(repo);

      final ok = await provider.submitBid('TM-1044', 0);
      expect(ok, isFalse);
      expect(provider.error?.kind, FailureKind.validation);

      final missing = await provider.submitBid('MISSING', 500);
      expect(missing, isFalse);
      expect(provider.error?.kind, FailureKind.notFound);
    });
  });
}
