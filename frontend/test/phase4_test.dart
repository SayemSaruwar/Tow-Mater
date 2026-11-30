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
import 'package:frontend/features/assess/scan/scan_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pumpWithProviders(
    WidgetTester tester, {
    required MockAssessmentRepository repo,
    required GoRouter router,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        key: ValueKey(repo),
        providers: [
          Provider<AssessmentRepository>.value(value: repo),
          Provider<QuestionnaireRepository>(
            create: (_) => MockQuestionnaireRepository(),
          ),
          ChangeNotifierProvider<AssessmentProvider>(
            create: (_) => AssessmentProvider(repo)..load(),
          ),
          ChangeNotifierProvider<QuestionnaireProvider>(
            create: (ctx) =>
                QuestionnaireProvider(ctx.read<QuestionnaireRepository>()),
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

  FilledButton continueButton(WidgetTester tester) {
    return tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Continue'),
        matching: find.byType(FilledButton),
      ),
    );
  }

  group('Phase 4: Scan & Assessing', () {
    testWidgets(
      '(a) Continue is disabled until all five shots are done',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        appRouter.go('/home');
        await tester.pumpWidget(const TowMaterApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Start assessment'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Fill questionnaire with demo answers (hasVisibleDamage = true).
        await tester.tap(find.text('Use demo answers'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Front · 1 of 5'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNull);

        // Capture one shot via sample photo -> still disabled.
        await tester.ensureVisible(find.text('Use sample photo'));
        await tester.tap(find.text('Use sample photo'));
        await tester.pump(const Duration(milliseconds: 850));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text('Back · 2 of 5'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNull);

        // Fill all remaining demo photos -> Continue enables.
        await tester.tap(find.text('Use demo photos'));
        await tester.pumpAndSettle();
        expect(continueButton(tester).onPressed, isNotNull);
      },
    );

    testWidgets(
      '(b) Damage is auto-completed when hasVisibleDamage is false and required when true',
      (WidgetTester tester) async {
        // Case 1: hasVisibleDamage == false
        final repoNoDamage = MockAssessmentRepository(stepDelay: Duration.zero);
        final draftNoDamage =
            await repoNoDamage.startNew(DeviceType.phone, 'Mirpur North');
        await repoNoDamage.saveAnswers(draftNoDamage.id, const [
          QuestionAnswer(questionId: 'b_cracks', value: 'None'),
          QuestionAnswer(questionId: 'b_body', value: ['Clean']),
          QuestionAnswer(questionId: 'b_liquid', value: 'Never'),
        ]);

        final routerNoDamage = GoRouter(
          initialLocation: '/assess/${draftNoDamage.id}/scan',
          routes: [
            GoRoute(
              path: '/assess/:id/scan',
              builder: (_, state) => ScanScreen(
                assessmentId: state.pathParameters['id']!,
                scanDelay: Duration.zero,
              ),
            ),
          ],
        );

        await pumpWithProviders(
          tester,
          repo: repoNoDamage,
          router: routerNoDamage,
        );

        await tester.ensureVisible(find.text('Damage'));
        await tester.tap(find.text('Damage'));
        await tester.pumpAndSettle();
        expect(
          find.text('Damage is internal. No photo needed for this step'),
          findsOneWidget,
        );

        // Case 2: hasVisibleDamage == true
        final repoWithDamage = MockAssessmentRepository(stepDelay: Duration.zero);
        final draftWithDamage =
            await repoWithDamage.startNew(DeviceType.phone, 'Mirpur North');
        await repoWithDamage.saveAnswers(draftWithDamage.id, const [
          QuestionAnswer(questionId: 'b_cracks', value: 'Severe'),
        ]);

        final routerWithDamage = GoRouter(
          initialLocation: '/assess/${draftWithDamage.id}/scan',
          routes: [
            GoRoute(
              path: '/assess/:id/scan',
              builder: (_, state) => ScanScreen(
                assessmentId: state.pathParameters['id']!,
                scanDelay: Duration.zero,
              ),
            ),
          ],
        );

        await pumpWithProviders(
          tester,
          repo: repoWithDamage,
          router: routerWithDamage,
        );

        await tester.ensureVisible(find.text('Damage'));
        await tester.tap(find.text('Damage'));
        await tester.pumpAndSettle();
        expect(
          find.text('Damage is internal. No photo needed for this step'),
          findsNothing,
        );
        expect(find.text('Use sample photo'), findsOneWidget);
      },
    );

    testWidgets(
      '(c) Retake all clears the shots',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(stepDelay: Duration.zero);
        final draft = await repo.startNew(DeviceType.phone, 'Mirpur North');

        final router = GoRouter(
          initialLocation: '/assess/${draft.id}/scan',
          routes: [
            GoRoute(
              path: '/assess/:id/scan',
              builder: (_, state) => ScanScreen(
                assessmentId: state.pathParameters['id']!,
                scanDelay: Duration.zero,
              ),
            ),
          ],
        );

        await pumpWithProviders(tester, repo: repo, router: router);

        await tester.tap(find.text('Use demo photos'));
        await tester.pumpAndSettle();
        expect(continueButton(tester).onPressed, isNotNull);

        await tester.ensureVisible(find.text('Retake all'));
        await tester.tap(find.text('Retake all'));
        await tester.pumpAndSettle();
        expect(find.text('Retake all photos?'), findsOneWidget);

        // Tap the primary "Retake all" button inside the confirmation sheet.
        await tester.tap(find.text('Retake all').last);
        await tester.pumpAndSettle();

        expect(find.text('Front · 1 of 5'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNull);
      },
    );

    testWidgets(
      '(d) Assessing checklist steps appear in order and navigates to diagnosis',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(
          stepDelay: const Duration(milliseconds: 20),
        );
        final draft = await repo.startNew(DeviceType.phone, 'Mirpur North');

        final router = GoRouter(
          initialLocation: '/assess/${draft.id}/assessing',
          routes: [
            GoRoute(
              path: '/assess/:id/assessing',
              builder: (_, state) => AssessingScreen(
                assessmentId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: '/assess/:id/diagnosis',
              builder: (_, _) => const Scaffold(
                body: Center(child: Text('Diagnosis: coming in Phase 5')),
              ),
            ),
          ],
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AssessmentRepository>.value(value: repo),
              Provider<QuestionnaireRepository>(
                create: (_) => MockQuestionnaireRepository(),
              ),
              ChangeNotifierProvider<AssessmentProvider>(
                create: (_) => AssessmentProvider(repo)..load(),
              ),
              ChangeNotifierProvider<QuestionnaireProvider>(
                create: (ctx) =>
                    QuestionnaireProvider(ctx.read<QuestionnaireRepository>()),
              ),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 5));

        for (final step in SeedData.processingSteps) {
          expect(find.text(step), findsOneWidget);
        }

        await tester.pumpAndSettle();
        expect(find.text('Diagnosis: coming in Phase 5'), findsOneWidget);
      },
    );

    testWidgets(
      '(e) Assessing error state shows Retry and recovers on retry',
      (WidgetTester tester) async {
        final repo = MockAssessmentRepository(
          stepDelay: const Duration(milliseconds: 10),
          failNextAssessment: true,
        );
        final draft = await repo.startNew(DeviceType.phone, 'Mirpur North');

        final router = GoRouter(
          initialLocation: '/assess/${draft.id}/assessing',
          routes: [
            GoRoute(
              path: '/assess/:id/assessing',
              builder: (_, state) => AssessingScreen(
                assessmentId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: '/assess/:id/diagnosis',
              builder: (_, _) => const Scaffold(
                body: Center(child: Text('Diagnosis: coming in Phase 5')),
              ),
            ),
          ],
        );

        await pumpWithProviders(tester, repo: repo, router: router);

        expect(find.text('Something went wrong'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(find.text('Something went wrong'), findsNothing);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.text('Diagnosis: coming in Phase 5'), findsOneWidget);
      },
    );
  });
}
