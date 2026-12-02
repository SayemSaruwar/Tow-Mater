import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/responsive_shell.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:provider/provider.dart';

void main() {
  group('Phase 8: End-to-end demo path & responsive dark/1.3x audit', () {
    testWidgets(
      'full demo path end to end updates Assessments & Profile, and Reset demo restores seed',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final assessments = MockAssessmentRepository(stepDelay: Duration.zero);
        final offers = MockOfferRepository(arrivalInterval: Duration.zero);
        final orders = MockOrderRepository();
        final handlers = MockHandlerRepository();
        final marketplace = MockMarketplaceRepository();
        final questionnaire = MockQuestionnaireRepository();
        final profile = MockProfileRepository();

        appRouter.go('/home');
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AssessmentRepository>.value(value: assessments),
              Provider<OfferRepository>.value(value: offers),
              Provider<OrderRepository>.value(value: orders),
              Provider<HandlerRepository>.value(value: handlers),
              Provider<MarketplaceRepository>.value(value: marketplace),
              Provider<QuestionnaireRepository>.value(value: questionnaire),
              Provider<ProfileRepository>.value(value: profile),
              ChangeNotifierProvider<AssessmentProvider>(
                create: (_) => AssessmentProvider(assessments)..load(),
              ),
              ChangeNotifierProvider<OfferProvider>(
                create: (_) => OfferProvider(offers),
              ),
              ChangeNotifierProvider<OrderProvider>(
                create: (_) => OrderProvider(orders)..load(),
              ),
              ChangeNotifierProvider<HandlerProvider>(
                create: (_) => HandlerProvider(handlers)..load(),
              ),
              ChangeNotifierProvider<MarketplaceProvider>(
                create: (_) => MarketplaceProvider(marketplace)..load(),
              ),
              ChangeNotifierProvider<QuestionnaireProvider>(
                create: (_) => QuestionnaireProvider(questionnaire),
              ),
              ChangeNotifierProvider<ProfileProvider>(
                create: (_) => ProfileProvider(profile),
              ),
            ],
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              scrollBehavior: const AppScrollBehavior(),
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              routerConfig: appRouter,
              builder: (context, child) => ResponsiveShell(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Home -> New assessment
        await tester.tap(find.text('Start assessment'));
        await tester.pumpAndSettle();
        expect(find.text('What type of device?'), findsOneWidget);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // 2. Questionnaire Part A -> demo answers -> Part B -> Scan
        await tester.tap(find.text('Use demo answers'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Part 2 of 2'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // 3. Scan -> demo photos -> Assessing -> Diagnosis
        await tester.tap(find.text('Use demo photos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Diagnosis'), findsOneWidget);
        await tester.tap(find.text('See the verdict'));
        await tester.pumpAndSettle();

        // 4. Verdict -> Report -> Publish
        expect(find.text('৳5,200 – ৳7,300'), findsOneWidget);
        await tester.tap(find.text('Build evidence report'));
        await tester.pumpAndSettle();

        expect(find.text('Tow-Mater report TM-1043-EV'), findsOneWidget);
        await tester.tap(find.text('Publish assessment'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Publish assessment').last);
        await tester.pumpAndSettle();

        // 5. Offers -> Accept -> Confirm
        expect(find.text('Dhaka Device Repair Hub'), findsWidgets);
        await tester.tap(find.text('Accept').last);
        await tester.pumpAndSettle();

        expect(find.text('Confirm transaction'), findsWidgets);
        await tester.tap(find.widgetWithText(FilledButton, 'Confirm transaction'));
        await tester.pumpAndSettle();

        // 6. Order tracking -> Advance to receipt -> Back to home
        expect(find.text('Order in progress'), findsOneWidget);
        expect(find.text('Advance step (demo)'), findsOneWidget);
        while (find.text('Advance step (demo)').evaluate().isNotEmpty) {
          await tester.tap(find.text('Advance step (demo)'));
          await tester.pumpAndSettle();
        }

        expect(find.text('Recovered'), findsOneWidget);
        expect(find.text('৳6,500'), findsOneWidget);

        await tester.tap(find.text('Back to home'));
        await tester.pumpAndSettle();
        expect(find.text('Diagnose & assess'), findsOneWidget);

        // 7. Assessments tab shows TM-1043 recovered ৳6,500
        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();
        expect(find.text('৳6,500'), findsOneWidget);

        // 8. Profile impact updated: 4, ৳31.2k, 1.6 kg
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('4'), findsOneWidget);
        expect(find.text('৳31.2k'), findsOneWidget);
        expect(find.text('1.6 kg'), findsOneWidget);

        // 9. Reset demo restores exact seed
        await tester.ensureVisible(find.text('Reset demo'));
        await tester.tap(find.text('Reset demo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset demo').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('3'), findsOneWidget);
        expect(find.text('৳24.7k'), findsOneWidget);
        expect(find.text('1.2 kg'), findsOneWidget);
      },
    );

    testWidgets(
      '360 px width, 1.3x text scale, and dark mode render all tabs without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        appRouter.go('/home');
        await tester.pumpWidget(const TowMaterApp());
        await tester.pumpAndSettle();
        expect(find.text('Diagnose & assess'), findsOneWidget);

        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();
        expect(find.text('Your recoveries'), findsOneWidget);

        await tester.tap(find.text('Marketplace'));
        await tester.pumpAndSettle();
        expect(find.text('Open near you'), findsOneWidget);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Your impact'), findsOneWidget);
      },
    );
  });
}
