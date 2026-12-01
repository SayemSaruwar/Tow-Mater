import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/models/models.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:frontend/data/seed/seed_data.dart';
import 'package:frontend/features/assess/assessing/assessing_screen.dart';
import 'package:frontend/features/assessments/assessment_detail_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  group('Phase 7.1: Carousel, Listings, Reopen & Validity', () {
    testWidgets(
      'a closed, valid assessment can be reopened and reaches Offers with stream restarting',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final assessmentsRepo =
            MockAssessmentRepository(stepDelay: Duration.zero);
        final offersRepo =
            MockOfferRepository(arrivalInterval: Duration.zero);
        final ordersRepo = MockOrderRepository();
        final handlersRepo = MockHandlerRepository();

        // Close TM-1043 without handover while it is still valid.
        await assessmentsRepo.closeWithoutHandover('TM-1043');

        final assessmentProvider = AssessmentProvider(assessmentsRepo);
        await assessmentProvider.load();
        final offerProvider = OfferProvider(offersRepo);
        final orderProvider = OrderProvider(ordersRepo);
        final handlerProvider = HandlerProvider(handlersRepo);

        final router = GoRouter(
          initialLocation: '/assessments/TM-1043',
          redirect: (context, state) => resolveAppRedirect(
            state.uri.path,
            orderProvider: orderProvider,
            assessmentProvider: assessmentProvider,
          ),
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const Scaffold(body: Text('Home')),
            ),
            GoRoute(
              path: '/assessments/:id',
              builder: (_, state) => AssessmentDetailScreen(
                assessmentId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: '/assess/:id/offers',
              builder: (_, state) => Scaffold(
                body: Center(
                  child: Text('Offers for ${state.pathParameters['id']}'),
                ),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AssessmentRepository>.value(value: assessmentsRepo),
              Provider<OfferRepository>.value(value: offersRepo),
              ChangeNotifierProvider<AssessmentProvider>.value(
                value: assessmentProvider,
              ),
              ChangeNotifierProvider<OfferProvider>.value(
                value: offerProvider,
              ),
              ChangeNotifierProvider<OrderProvider>.value(
                value: orderProvider,
              ),
              ChangeNotifierProvider<HandlerProvider>.value(
                value: handlerProvider,
              ),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Request offers again'), findsOneWidget);
        expect(find.textContaining('Valuation valid until'), findsOneWidget);

        await tester.tap(find.text('Request offers again'));
        await tester.pumpAndSettle();

        expect(find.text('Offers for TM-1043'), findsOneWidget);
        expect(offerProvider.offers.length, 4);
      },
    );

    testWidgets(
      'an expired assessment shows Refresh valuation, no offers button, and refresh creates version 2',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = MockAssessmentRepository(
          stepDelay: const Duration(milliseconds: 5),
        );
        final provider = AssessmentProvider(repo);
        await provider.load();

        final router = GoRouter(
          initialLocation: '/assessments/TM-1040',
          routes: [
            GoRoute(
              path: '/assessments/:id',
              builder: (_, state) => AssessmentDetailScreen(
                assessmentId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: '/assess/:id/assessing',
              builder: (_, state) => AssessingScreen(
                assessmentId: state.pathParameters['id']!,
                isRefresh: state.uri.queryParameters['refresh'] == '1',
              ),
            ),
            GoRoute(
              path: '/assess/:id/verdict',
              builder: (_, _) => const Scaffold(
                body: Center(child: Text('Refreshed Verdict')),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AssessmentRepository>.value(value: repo),
              ChangeNotifierProvider<AssessmentProvider>.value(value: provider),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Refresh valuation'), findsOneWidget);
        expect(find.text('Request offers again'), findsNothing);
        expect(find.textContaining('Valuation expired on'), findsOneWidget);

        await tester.tap(find.text('Refresh valuation'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.text('Refreshed Verdict'), findsOneWidget);

        final refreshed = await repo.getById('TM-1040');
        expect(refreshed?.version, 2);
        expect(refreshed?.isExpired, isFalse);
      },
    );

    test('a listing cannot be constructed without an assessment reference', () {
      expect(
        () => MarketplaceCase(
          id: 'TM-9999',
          deviceName: 'Test phone',
          condition: 'Good',
          area: 'Gulshan',
          distanceKm: 1.0,
          expectedBdt: 5000,
          type: DeviceType.phone,
          assessmentId: '',
          assessmentVersion: 1,
          findings: SeedData.demoFindings,
        ),
        throwsAssertionError,
      );

      expect(
        () => MarketplaceCase.fromAssessment(
          id: 'TM-9999',
          assessment: const Assessment(
            id: 'TM-1043',
            deviceType: DeviceType.phone,
            deviceName: 'Test phone',
            modelNumber: 'X',
            pickupArea: 'Gulshan',
            photoCount: 0,
            status: AssessmentStatus.draft,
          ),
          condition: 'Good',
          distanceKm: 1.0,
          expectedBdt: 5000,
        ),
        throwsArgumentError,
      );
    });

    testWidgets(
      'Home Recent assessments carousel scrolls horizontally with a mouse drag',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        appRouter.go('/home');
        await tester.pumpWidget(const TowMaterApp());
        await tester.pumpAndSettle();

        final pageView = find.byType(PageView);
        expect(pageView, findsOneWidget);
        await tester.ensureVisible(pageView);
        await tester.pumpAndSettle();

        final a12Before = tester.getTopLeft(find.text('Samsung Galaxy A12')).dx;

        final gesture = await tester.startGesture(
          tester.getCenter(pageView),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 6; i++) {
          await gesture.moveBy(const Offset(-45, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await tester.pumpAndSettle();

        final a12After = tester.getTopLeft(find.text('Samsung Galaxy A12')).dx;
        expect(a12After, lessThan(a12Before));
      },
    );
  });
}
