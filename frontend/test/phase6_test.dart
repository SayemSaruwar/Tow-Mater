import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/models/models.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/widgets.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:frontend/data/seed/seed_data.dart';
import 'package:frontend/features/exchange/offers/offers_screen.dart';
import 'package:frontend/features/exchange/order/confirm_order_screen.dart';
import 'package:frontend/features/exchange/order/order_tracking_screen.dart';
import 'package:frontend/features/exchange/order/receipt_screen.dart';
import 'package:frontend/features/home/home_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _ControlledOfferRepository implements OfferRepository {
  _ControlledOfferRepository(this._controller);

  final StreamController<List<Offer>> _controller;
  Offer? acceptedOffer;

  @override
  Stream<List<Offer>> offersFor(String assessmentId) => _controller.stream;

  @override
  Future<Offer> accept(Offer offer) async {
    acceptedOffer = offer;
    return offer;
  }

  @override
  void reset() {
    acceptedOffer = null;
  }
}

void main() {
  Future<GoRouter> pumpExchangeApp(
    WidgetTester tester, {
    required String initialLocation,
    OfferRepository? offerRepo,
    OrderRepository? orderRepo,
    AssessmentRepository? assessmentRepo,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final effectiveOfferRepo =
        offerRepo ?? MockOfferRepository(arrivalInterval: Duration.zero);
    final effectiveOrderRepo = orderRepo ?? MockOrderRepository();
    final effectiveAssessmentRepo =
        assessmentRepo ?? MockAssessmentRepository(stepDelay: Duration.zero);
    final handlerRepo = MockHandlerRepository();

    final router = GoRouter(
      initialLocation: initialLocation,
      redirect: (context, state) => resolveAppRedirect(
        state.uri.path,
        orderProvider: context.read<OrderProvider>(),
        assessmentProvider: context.read<AssessmentProvider>(),
      ),
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const HomeScreen(),
        ),
        GoRoute(
          path: '/assess/:id/scan',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Scan')),
          ),
        ),
        GoRoute(
          path: '/assess/:id/report',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Report')),
          ),
        ),
        GoRoute(
          path: '/assess/:id/offers',
          builder: (_, state) => OffersScreen(
            assessmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/assess/:id/order/confirm',
          builder: (_, state) => ConfirmOrderScreen(
            assessmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (_, state) => OrderTrackingScreen(
            orderId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/orders/:id/receipt',
          builder: (_, state) => ReceiptScreen(
            orderId: state.pathParameters['id']!,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        key: ValueKey(Object.hash(offerRepo, orderRepo, assessmentRepo)),
        providers: [
          Provider<AssessmentRepository>.value(value: effectiveAssessmentRepo),
          Provider<OfferRepository>.value(value: effectiveOfferRepo),
          Provider<OrderRepository>.value(value: effectiveOrderRepo),
          Provider<HandlerRepository>.value(value: handlerRepo),
          ChangeNotifierProvider<AssessmentProvider>(
            create: (_) => AssessmentProvider(effectiveAssessmentRepo)..load(),
          ),
          ChangeNotifierProvider<OfferProvider>(
            create: (_) => OfferProvider(effectiveOfferRepo),
          ),
          ChangeNotifierProvider<OrderProvider>(
            create: (_) => OrderProvider(effectiveOrderRepo),
          ),
          ChangeNotifierProvider<HandlerProvider>(
            create: (_) => HandlerProvider(handlerRepo)..load(),
          ),
        ],
        child: MaterialApp.router(
          theme: theme ?? AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
    return router;
  }

  group('Phase 6: Offers, Confirm, Tracking, Receipt', () {
    testWidgets(
      '(a) offers arrive in order and the counter reads 1 to 4 of 4',
      (WidgetTester tester) async {
        final controller = StreamController<List<Offer>>();
        addTearDown(controller.close);
        final offerRepo = _ControlledOfferRepository(controller);

        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
          offerRepo: offerRepo,
        );
        await tester.pump();

        expect(find.text('Waiting for offers…'), findsOneWidget);
        expect(find.text('0 of 4 handlers have responded'), findsOneWidget);
        expect(find.text('Simulated market data'), findsOneWidget);

        for (var i = 1; i <= SeedData.demoOffers.length; i++) {
          controller.add(SeedData.demoOffers.sublist(0, i));
          await tester.pump();
          expect(find.text('$i of 4 handlers have responded'), findsOneWidget);
        }
      },
    );

    testWidgets(
      '(b) ranking is Repair Hub, Mirpur Mobile Traders, Dhaka Used Device Market, Formal E-Waste Recycler by net',
      (WidgetTester tester) async {
        final controller = StreamController<List<Offer>>();
        addTearDown(controller.close);
        final offerRepo = _ControlledOfferRepository(controller);

        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
          offerRepo: offerRepo,
        );
        await tester.pump();

        // Emit in reverse order to verify dynamic sorting by net descending.
        controller.add(SeedData.demoOffers.reversed.toList());
        await tester.pumpAndSettle();

        final rows = tester.widgetList<OfferRow>(find.byType(OfferRow)).toList();
        expect(rows[0].handlerName, 'Dhaka Device Repair Hub');
        expect(rows[0].rank, 1);
        expect(rows[1].handlerName, 'Mirpur Mobile Traders');
        expect(rows[1].rank, 2);
        expect(rows[2].handlerName, 'Dhaka Used Device Market');
        expect(rows[2].rank, 3);

        await tester.scrollUntilVisible(
          find.text('Formal E-Waste Recycler'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final allRows =
            tester.widgetList<OfferRow>(find.byType(OfferRow)).toList();
        expect(allRows.last.handlerName, 'Formal E-Waste Recycler');
        expect(allRows.last.rank, 4);
      },
    );

    testWidgets(
      '(c) Best overall card shows ৳1,700 and net ৳6,500',
      (WidgetTester tester) async {
        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
        );
        await tester.pumpAndSettle();

        final bestCard = tester.widget<BestOfferCard>(
          find.byType(BestOfferCard),
        );
        expect(bestCard.handlerName, 'Dhaka Device Repair Hub');
        expect(bestCard.amountText, '৳1,700');
        expect(bestCard.subtitle, 'Repair quote · net to you ৳6,500');
        expect(bestCard.metaText, '1.8 km · Verified · 84 cases done');
      },
    );

    testWidgets(
      '(d) each offer type opens the right sheet text',
      (WidgetTester tester) async {
        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
        );
        await tester.pumpAndSettle();

        // Repair quote via Details button on BestOfferCard.
        await tester.tap(find.text('Details'));
        await tester.pumpAndSettle();
        expect(find.text('Repair quote: ৳1,700'), findsOneWidget);
        expect(
          find.text(
            'Expected net ৳6,500 after resale. '
            'The repair partner confirms the price after a physical check.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();

        // Buy offer via info icon on row 2 (Mirpur Mobile Traders).
        final infoIcons = find.byTooltip('Offer details');
        await tester.ensureVisible(infoIcons.at(1));
        await tester.tap(infoIcons.at(1));
        await tester.pumpAndSettle();
        expect(find.text('Buy offer'), findsOneWidget);
        expect(
          find.text(
            'Paid on handover. A physical check can change the final price.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();

        // Scrap offer via info icon on row 4 (Formal E-Waste Recycler).
        await tester.ensureVisible(infoIcons.at(3));
        await tester.tap(infoIcons.at(3));
        await tester.pumpAndSettle();
        expect(find.text('Scrap offer'), findsOneWidget);
        expect(
          find.text('Formal material recovery with a recovery record.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '(e) Confirm shows the privacy note with the handler name',
      (WidgetTester tester) async {
        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Accept').last);
        await tester.pumpAndSettle();

        expect(find.text('Confirm transaction'), findsNWidgets(2));
        expect(find.text('Order TM-1043'), findsOneWidget);
        expect(find.text('Repair quote ৳1,700'), findsOneWidget);
        expect(
          find.text('Expected net after resale ৳6,500'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Your address and phone are shared with Dhaka Device Repair Hub for this handover only.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '(f) repair order has 6 steps, others have 5, and Advance goes through all to receipt',
      (WidgetTester tester) async {
        // 1. Repair order (6 steps)
        final repairOrderRepo = MockOrderRepository();
        await repairOrderRepo.createFromOffer(
          handler: SeedData.handlers.first,
          offer: SeedData.demoOffers.first,
          pickupWindow: SeedData.pickupWindows.first,
        );

        await pumpExchangeApp(
          tester,
          initialLocation: '/orders/TM-1043',
          orderRepo: repairOrderRepo,
        );
        await tester.pumpAndSettle();

        expect(find.text('Offer accepted'), findsOneWidget);
        expect(find.text('Handover scheduled'), findsOneWidget);
        expect(find.text('Device handed over'), findsOneWidget);
        expect(find.text('Repair verified'), findsOneWidget);
        expect(find.text('Device sold'), findsOneWidget);
        expect(find.text('Recovered'), findsOneWidget);

        // Starts at handoverScheduled (2 Done, 1 Next, 3 Pending).
        expect(find.text('Done'), findsNWidgets(2));
        expect(find.text('Next'), findsOneWidget);
        expect(find.text('Pending'), findsNWidgets(3));

        for (var i = 0; i < 4; i++) {
          await tester.tap(find.text('Advance step (demo)'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Recovery receipt'), findsOneWidget);

        // 2. Buy order (5 steps)
        final buyOrderRepo = MockOrderRepository();
        await buyOrderRepo.createFromOffer(
          handler: SeedData.handlers[1],
          offer: SeedData.demoOffers[1],
          pickupWindow: SeedData.pickupWindows.first,
        );

        await pumpExchangeApp(
          tester,
          initialLocation: '/orders/TM-1043',
          orderRepo: buyOrderRepo,
        );
        await tester.pumpAndSettle();

        expect(find.text('Offer accepted'), findsOneWidget);
        expect(find.text('Handover scheduled'), findsOneWidget);
        expect(find.text('Device handed over'), findsOneWidget);
        expect(find.text('Received and inspected'), findsOneWidget);
        expect(find.text('Recovered'), findsOneWidget);
        expect(find.text('Repair verified'), findsNothing);
        expect(find.text('Device sold'), findsNothing);

        for (var i = 0; i < 3; i++) {
          await tester.tap(find.text('Advance step (demo)'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Recovery receipt'), findsOneWidget);
      },
    );

    testWidgets(
      '(g) receipt amount equals the order net and marks assessment recovered',
      (WidgetTester tester) async {
        final assessmentRepo = MockAssessmentRepository(stepDelay: Duration.zero);
        final orderRepo = MockOrderRepository();
        await orderRepo.createFromOffer(
          handler: SeedData.handlers[1],
          offer: SeedData.demoOffers[1],
          pickupWindow: SeedData.pickupWindows.first,
        );

        await pumpExchangeApp(
          tester,
          initialLocation: '/orders/TM-1043/receipt',
          orderRepo: orderRepo,
          assessmentRepo: assessmentRepo,
        );
        await tester.pumpAndSettle();

        expect(find.text('TM-1043 · Mirpur Mobile Traders'), findsOneWidget);
        expect(find.text('Recovery receipt'), findsOneWidget);
        expect(find.text('৳6,100'), findsOneWidget);
        expect(find.text('Estimated net recovery.'), findsOneWidget);

        final updated = await assessmentRepo.getById('TM-1043');
        expect(updated?.recoveredBdt, 6100);
        expect(updated?.outcomeText, 'Sold as-is ৳6,100');
      },
    );

    testWidgets(
      '(h) Keep the device instead closes the assessment without creating an order',
      (WidgetTester tester) async {
        final assessmentRepo = MockAssessmentRepository(stepDelay: Duration.zero);
        final offerRepo = MockOfferRepository(arrivalInterval: Duration.zero);
        final orderRepo = MockOrderRepository();

        await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
          offerRepo: offerRepo,
          orderRepo: orderRepo,
          assessmentRepo: assessmentRepo,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Keep the device instead'));
        await tester.pumpAndSettle();

        expect(find.text('Keep your device?'), findsOneWidget);
        expect(
          find.text(
            'The assessment closes without a handover. Your valuation stays on file.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Keep device'));
        await tester.pumpAndSettle();

        expect(find.text('Tow-Mater'), findsOneWidget);
        expect(offerRepo.acceptedOffer, isNull);
        final updated = await assessmentRepo.getById('TM-1043');
        expect(updated?.status, AssessmentStatus.completed);
        expect(updated?.published, isFalse);
      },
    );

    testWidgets(
      '(i) system back on tracking after Confirm goes Home and Offers is not in stack',
      (WidgetTester tester) async {
        final router = await pumpExchangeApp(
          tester,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/offers',
        );
        await tester.pumpAndSettle();

        // Accept best offer -> Confirm transaction.
        await tester.tap(find.text('Accept').last);
        await tester.pumpAndSettle();
        expect(find.text('Confirm transaction'), findsNWidgets(2));

        // Confirm transaction -> Order tracking (/orders/TM-1043).
        await tester.tap(find.text('Confirm transaction').last);
        await tester.pumpAndSettle();
        expect(find.text('Order in progress'), findsOneWidget);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/orders/TM-1043',
        );

        // Simulate Android system back press.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
        expect(router.canPop(), isFalse);
        expect(find.text('Tow-Mater'), findsOneWidget);
        expect(find.text('Offers'), findsNothing);
      },
    );

    testWidgets(
      '(j) after acknowledging an order, receipt and tracking redirect to Home without a loop',
      (WidgetTester tester) async {
        final orderRepo = MockOrderRepository();
        await orderRepo.createFromOffer(
          handler: SeedData.handlers.first,
          offer: SeedData.demoOffers.first,
          pickupWindow: SeedData.pickupWindows.first,
        );

        final router = await pumpExchangeApp(
          tester,
          initialLocation: '/orders/TM-1043/receipt',
          orderRepo: orderRepo,
        );
        await tester.pumpAndSettle();

        expect(find.text('Recovery receipt'), findsOneWidget);

        await tester.tap(find.text('Back to home'));
        await tester.pumpAndSettle();

        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
        expect(find.text('Tow-Mater'), findsOneWidget);

        // Browser Back to receipt redirects to Home.
        router.go('/orders/TM-1043/receipt');
        await tester.pumpAndSettle();
        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');

        // Browser Back to tracking redirects to Home.
        router.go('/orders/TM-1043');
        await tester.pumpAndSettle();
        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');

        // Browser Back to flow routes redirects to Home.
        router.go('/assess/TM-1043/scan');
        await tester.pumpAndSettle();
        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
      },
    );

    testWidgets(
      '(k) navigating to Offers with an existing in-progress order redirects to tracking without a loop',
      (WidgetTester tester) async {
        final orderRepo = MockOrderRepository();
        await orderRepo.createFromOffer(
          handler: SeedData.handlers.first,
          offer: SeedData.demoOffers.first,
          pickupWindow: SeedData.pickupWindows.first,
        );

        final router = await pumpExchangeApp(
          tester,
          initialLocation: '/assess/TM-1043/offers',
          orderRepo: orderRepo,
        );
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/orders/TM-1043',
        );
        expect(find.text('Order in progress'), findsOneWidget);

        // Also Confirm redirects to tracking when order already exists.
        router.go('/assess/TM-1043/order/confirm');
        await tester.pumpAndSettle();
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/orders/TM-1043',
        );
      },
    );
  });
}
