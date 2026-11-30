import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:frontend/data/seed/seed_data.dart';
import 'package:frontend/features/assess/diagnosis/diagnosis_screen.dart';
import 'package:frontend/features/assess/verdict/verdict_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pumpRoute(
    WidgetTester tester, {
    required MockAssessmentRepository repo,
    required String initialLocation,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/assess/:id/diagnosis',
          builder: (_, state) => DiagnosisScreen(
            assessmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/assess/:id/verdict',
          builder: (_, state) => VerdictScreen(
            assessmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/assess/:id/report',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Report: coming in 5B')),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        key: ValueKey(repo),
        providers: [
          Provider<AssessmentRepository>.value(value: repo),
          ChangeNotifierProvider<AssessmentProvider>(
            create: (_) => AssessmentProvider(repo)..load(),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Phase 5A: Diagnosis & Verdict', () {
    testWidgets(
      '(a) Diagnosis renders the 7 findings in order with the right evidence labels',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpRoute(
          tester,
          repo: repo,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/diagnosis',
        );

        expect(
          find.text('Samsung Galaxy A13 · Assessment TM-1043'),
          findsOneWidget,
        );

        final expectedLabels = [
          'Model',
          'Display',
          'Body',
          'Camera',
          'USB port',
          'Battery',
          'Charging',
        ];
        double previousY = -1;
        for (final label in expectedLabels) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          final y = tester.getTopLeft(finder).dy;
          expect(y, greaterThan(previousY));
          previousY = y;
        }

        expect(find.text('AI identified'), findsOneWidget);
        expect(find.text('Observed'), findsNWidgets(3));
        expect(find.text('Uncertain'), findsOneWidget);
        expect(find.text('You reported'), findsNWidgets(2));
      },
    );

    testWidgets(
      '(b) tapping Display shows the "A photo can\'t show…" note',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpRoute(
          tester,
          repo: repo,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/diagnosis',
        );

        await tester.tap(find.text('Display'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('A photo can\'t show: touch response'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '(c) confirming a different model changes the Model row label to You reported',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpRoute(
          tester,
          repo: repo,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/diagnosis',
        );

        // Before: 2 "You reported" (Battery, Charging) and 1 "AI identified" (Model).
        expect(find.text('AI identified'), findsOneWidget);
        expect(find.text('You reported'), findsNWidgets(2));

        await tester.tap(find.text('Model'));
        await tester.pumpAndSettle();

        expect(find.text('Why we think so'), findsOneWidget);
        await tester.tap(find.text('Choose a different model'));
        await tester.pumpAndSettle();

        expect(find.text('Choose your model'), findsOneWidget);
        await tester.tap(find.text('Redmi Note 10'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();

        expect(find.text('AI identified'), findsNothing);
        expect(find.text('You reported'), findsNWidgets(3));
        expect(
          find.text('Redmi Note 10 · Assessment TM-1043'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '(d) Verdict shows ৳5,200 – ৳7,300 and Confidence 78% by default',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpRoute(
          tester,
          repo: repo,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/verdict',
        );

        expect(find.text('Samsung Galaxy A13 · Mirpur North'), findsOneWidget);
        expect(find.text('Simulated market data'), findsOneWidget);
        expect(find.text('Recommended'), findsOneWidget);
        expect(find.text('Repair, then sell'), findsOneWidget);
        expect(find.text('৳5,200 – ৳7,300'), findsOneWidget);
        expect(find.text('Confidence 78%'), findsOneWidget);
      },
    );

    testWidgets(
      '(e) & (f) choosing Scrap shows ৳280 – ৳450, salvage list, and Recommended stays visible',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpRoute(
          tester,
          repo: repo,
          initialLocation: '/assess/${SeedData.demoAssessment.id}/verdict',
        );

        await tester.ensureVisible(find.text('Scrap for materials'));
        await tester.tap(find.text('Scrap for materials'));
        await tester.pumpAndSettle();

        // Dominant card is now "Your choice" with Scrap range & confidence.
        expect(find.text('Your choice'), findsOneWidget);
        expect(find.text('৳280 – ৳450'), findsOneWidget);
        expect(find.text('Confidence 90%'), findsOneWidget);

        // Salvage list appears.
        expect(find.text('What still works?'), findsOneWidget);
        expect(find.text('Battery'), findsOneWidget);
        expect(find.text('৳60 – ৳120'), findsOneWidget);

        // "Repair, then sell" and "Recommended" stay visible under Other options.
        expect(find.text('Repair, then sell'), findsOneWidget);
        expect(find.text('Recommended'), findsOneWidget);
      },
    );
  });
}
