import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/repositories/repositories.dart';
import 'package:frontend/data/seed/seed_data.dart';
import 'package:frontend/features/assess/report/report_screen.dart';
import 'package:frontend/features/assessments/assessments_screen.dart';
import 'package:frontend/features/home/home_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pumpReport(
    WidgetTester tester, {
    required MockAssessmentRepository repo,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/assess/${SeedData.demoAssessment.id}/report',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const HomeScreen(),
        ),
        GoRoute(
          path: '/assessments',
          builder: (_, _) => const AssessmentsScreen(),
        ),
        GoRoute(
          path: '/assess/:id/report',
          builder: (_, state) => ReportScreen(
            assessmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/assess/:id/published',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Offers: coming in Phase 6')),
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

  group('Phase 5B: Report & Publish', () {
    testWidgets(
      '(a) counts equal 3 / 2 / 1 from the seed',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpReport(tester, repo: repo);

        expect(find.text('Evidence report'), findsOneWidget);
        expect(find.text('Every finding, with its source'), findsOneWidget);
        expect(find.text('Tow-Mater report TM-1043-EV'), findsOneWidget);
        expect(
          find.text('Reported: Cracked screen, Battery drains fast, Charges slowly'),
          findsOneWidget,
        );

        expect(find.text('3'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
      },
    );

    testWidgets(
      '(b) confidence column values match the seed',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpReport(tester, repo: repo);

        expect(find.text('91%'), findsOneWidget);
        expect(find.text('96%'), findsOneWidget);
        expect(find.text('82%'), findsOneWidget);
        expect(find.text('68%'), findsOneWidget);
        expect(find.text('78%'), findsOneWidget);
        expect(find.text('n/a'), findsNWidgets(2));
      },
    );

    testWidgets(
      '(c) Save and finish saves and returns Home with toast',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpReport(tester, repo: repo);

        await tester.tap(find.text('Save and finish'));
        await tester.pumpAndSettle();

        expect(find.text('Tow-Mater'), findsOneWidget);
        expect(find.text('Assessment saved'), findsOneWidget);
      },
    );

    testWidgets(
      '(d) Publish sheet shows privacy text and Publish navigates to placeholder',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await pumpReport(tester, repo: repo);

        await tester.tap(find.text('Publish assessment'));
        await tester.pumpAndSettle();

        expect(find.text('Share with verified handlers'), findsOneWidget);
        expect(
          find.text(
            'Handlers see device facts and evidence. Your address, phone and IMEI stay hidden.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Publish assessment').last);
        await tester.pumpAndSettle();

        expect(find.text('Offers: coming in Phase 6'), findsOneWidget);
        final updated = await repo.getById(SeedData.demoAssessment.id);
        expect(updated?.published, isTrue);
      },
    );

    testWidgets(
      '(e) saved assessment appears in the Assessments list',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        await repo.completeReport(SeedData.demoAssessment.id);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AssessmentRepository>.value(value: repo),
              ChangeNotifierProvider<AssessmentProvider>(
                create: (_) => AssessmentProvider(repo)..load(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const AssessmentsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Your recoveries'), findsOneWidget);
        expect(find.text('Repair, then sell'), findsOneWidget);
        expect(find.text('৳5,200 – ৳7,300'), findsOneWidget);
      },
    );
  });
}
