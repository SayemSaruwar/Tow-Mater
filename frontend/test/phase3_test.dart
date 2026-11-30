import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/models/models.dart';
import 'package:frontend/data/repositories/assessment_repository.dart';
import 'package:frontend/features/assess/questionnaire/description_analyzer.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/home');
    await tester.pumpWidget(const TowMaterApp());
    await tester.pumpAndSettle();
  }

  Future<void> startNewPhoneAssessment(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Start assessment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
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

  group('Phase 3: New assessment & Questionnaire', () {
    testWidgets(
      '(a) Continue stays disabled for non-phone types',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Start assessment'));
        await tester.pumpAndSettle();

        expect(find.text('What type of device?'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNotNull);

        for (final label in ['Laptop', 'Tablet', 'Appliance']) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();

          expect(
            find.text('Only phone assessments are built in this demo'),
            findsOneWidget,
          );
          expect(continueButton(tester).onPressed, isNull);
        }

        await tester.tap(find.text('Phone'));
        await tester.pumpAndSettle();
        expect(
          find.text('Only phone assessments are built in this demo'),
          findsNothing,
        );
        expect(continueButton(tester).onPressed, isNotNull);
      },
    );

    testWidgets(
      '(b) required questions block Continue and show missing feedback',
      (WidgetTester tester) async {
        await startNewPhoneAssessment(tester);

        expect(find.text('Device details'), findsOneWidget);
        expect(find.text('Part 1 of 2'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNull);

        // Tapping disabled Continue reveals which questions are missing.
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('Required'), findsWidgets);
        expect(find.textContaining('Please answer:'), findsOneWidget);
      },
    );

    testWidgets(
      '(c) answers survive Back and Forward',
      (WidgetTester tester) async {
        await startNewPhoneAssessment(tester);

        // Fill Part A manually.
        await tester.tap(find.text('Samsung'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Select model'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Samsung Galaxy A13'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('64 GB / 4 GB'));
        await tester.tap(find.text('64 GB / 4 GB'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('2–4 years'));
        await tester.tap(find.text('2–4 years'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Original box'), 200);
        await tester.ensureVisible(find.text('Original box'));
        await tester.tap(find.text('Original box'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Warranty left'), 200);
        await tester.ensureVisible(find.text('No'));
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Previous repairs'), 200);
        await tester.ensureVisible(find.text('Board'));
        await tester.tap(find.text('Board'));
        await tester.pumpAndSettle();

        expect(continueButton(tester).onPressed, isNotNull);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Now on Part B.
        expect(find.text('Condition'), findsOneWidget);
        expect(find.text('Part 2 of 2'), findsOneWidget);

        // Go Back to Part A.
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        expect(find.text('Device details'), findsOneWidget);
        expect(find.text('Samsung Galaxy A13'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNotNull);

        // Go Forward to Part B again.
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('Condition'), findsOneWidget);
      },
    );

    testWidgets(
      '(d) Use demo answers produces a valid completed form',
      (WidgetTester tester) async {
        await startNewPhoneAssessment(tester);

        await tester.tap(find.text('Use demo answers'));
        await tester.pumpAndSettle();

        expect(continueButton(tester).onPressed, isNotNull);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Condition'), findsOneWidget);
        expect(continueButton(tester).onPressed, isNotNull);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Front · 1 of 5'), findsOneWidget);
      },
    );

    test('description analyzer mock maps keywords and derives visible damage', () {
      expect(
        analyzeDescriptionMock('Speaker crackles on calls'),
        'Audio › Speaker or microphone',
      );
      expect(
        MockAssessmentRepository.deriveHasVisibleDamage(const [
          QuestionAnswer(questionId: 'b_cracks', value: 'None'),
          QuestionAnswer(questionId: 'b_body', value: ['Clean']),
          QuestionAnswer(questionId: 'b_liquid', value: 'Never'),
        ]),
        isFalse,
      );
      expect(
        MockAssessmentRepository.deriveHasVisibleDamage(const [
          QuestionAnswer(questionId: 'b_cracks', value: 'Severe'),
        ]),
        isTrue,
      );
    });
  });
}
