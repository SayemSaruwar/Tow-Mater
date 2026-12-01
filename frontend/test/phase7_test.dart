import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/widgets/widgets.dart';
import 'package:frontend/data/providers/providers.dart';
import 'package:frontend/data/seed/seed_data.dart';
import 'package:provider/provider.dart';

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

  group('Phase 7: Tabs & Handlers', () {
    testWidgets(
      '(a) Home shows recent assessments and stepper, and Continue resumes at saved step',
      (WidgetTester tester) async {
        await pumpApp(tester);

        expect(find.text('Diagnose & assess'), findsOneWidget);
        expect(find.text('Scan'), findsOneWidget);
        expect(find.text('Diagnose'), findsOneWidget);
        expect(find.text('Get offers'), findsOneWidget);

        expect(find.text('Recent assessments'), findsOneWidget);
        expect(find.text('Step 5 of 7'), findsOneWidget);
        expect(find.text('Continue'), findsOneWidget);

        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // TM-1043 is at Step 5, so Continue resumes at Diagnosis.
        expect(find.text('Diagnosis'), findsOneWidget);
        expect(find.text('Evidence'), findsOneWidget);
      },
    );

    testWidgets(
      '(b) Assessments segments filter correctly',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();

        expect(find.text('Your recoveries'), findsOneWidget);
        expect(find.text('Continue'), findsOneWidget);
        expect(find.text('ThinkPad T480'), findsOneWidget);

        // In progress: only TM-1043.
        await tester.tap(find.text('In progress'));
        await tester.pumpAndSettle();
        expect(find.text('Continue'), findsOneWidget);
        expect(find.text('ThinkPad T480'), findsNothing);

        // Completed: past assessments only.
        await tester.tap(find.text('Completed'));
        await tester.pumpAndSettle();
        expect(find.text('Continue'), findsNothing);
        expect(find.text('ThinkPad T480'), findsOneWidget);
        expect(find.text('Ceiling fan'), findsOneWidget);
      },
    );

    testWidgets(
      '(c) opening a finished assessment shows read-only view without flow buttons',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Completed'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('ThinkPad T480'));
        await tester.pumpAndSettle();

        expect(find.text('TM-1041'), findsOneWidget);
        expect(find.text('ThinkPad T480'), findsOneWidget);
        expect(find.text('৳18,500'), findsOneWidget);

        // No flow buttons on the read-only route.
        expect(find.text('Publish assessment'), findsNothing);
        expect(find.text('See the verdict'), findsNothing);
        expect(find.text('Build evidence report'), findsNothing);
      },
    );

    testWidgets(
      '(d) Marketplace filter chips filter the cases',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Marketplace'));
        await tester.pumpAndSettle();

        expect(find.text('ThinkPad T480'), findsOneWidget);
        expect(find.text('Redmi Note 10'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(AppChip),
            matching: find.text('Buy'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ThinkPad T480'), findsOneWidget);
        expect(find.text('Redmi Note 10'), findsNothing);
        expect(find.text('Ceiling fan'), findsNothing);

        await tester.tap(
          find.descendant(
            of: find.byType(AppChip),
            matching: find.text('Scrap'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ThinkPad T480'), findsNothing);
        expect(find.text('Ceiling fan'), findsOneWidget);
        expect(find.text('Microwave oven'), findsOneWidget);
      },
    );

    testWidgets(
      '(e) Bid sheet rejects empty/zero and accepts ৳17,000',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Marketplace'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('ThinkPad T480'));
        await tester.pumpAndSettle();

        // Now on read-only listing detail screen (/marketplace/TM-1044).
        expect(find.text('Evidence report'), findsOneWidget);
        expect(find.text('Expected recovery ৳18,500'), findsOneWidget);

        await tester.tap(find.text('Submit offer'));
        await tester.pumpAndSettle();

        // Empty submission rejected.
        await tester.tap(find.text('Submit offer').last);
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a positive whole number in ৳.'),
          findsOneWidget,
        );

        // Zero submission rejected.
        await tester.enterText(find.byType(TextField).last, '0');
        await tester.tap(find.text('Submit offer').last);
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a positive whole number in ৳.'),
          findsOneWidget,
        );

        // Valid 17000 submission accepted.
        await tester.enterText(find.byType(TextField).last, '17000');
        await tester.tap(find.text('Submit offer').last);
        await tester.pumpAndSettle();

        expect(find.text('Offer of ৳17,000 submitted'), findsOneWidget);
        expect(find.text('Submit offer'), findsNothing);

        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('Offer sent'), findsOneWidget);
      },
    );

    testWidgets(
      '(f) & (g) Profile impact updates after recovery and Reset demo restores seed',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(find.text('3'), findsOneWidget);
        expect(find.text('৳24.7k'), findsOneWidget);
        expect(find.text('1.2 kg'), findsOneWidget);

        // Complete a recovery on TM-1043 (৳6,500).
        final profileContext = tester.element(find.text('Your impact'));
        await profileContext
            .read<AssessmentProvider>()
            .markRecovered('TM-1043', SeedData.demoOffers.first);
        await tester.pumpAndSettle();

        expect(find.text('4'), findsOneWidget);
        expect(find.text('৳31.2k'), findsOneWidget);
        expect(find.text('1.6 kg'), findsOneWidget);

        // Reset demo restores seeded impact and returns Home.
        await tester.ensureVisible(find.text('Reset demo'));
        await tester.tap(find.text('Reset demo'));
        await tester.pumpAndSettle();

        expect(find.text('Reset demo?'), findsOneWidget);
        await tester.tap(find.text('Reset demo').last);
        await tester.pumpAndSettle();

        expect(find.text('Diagnose & assess'), findsOneWidget);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('3'), findsOneWidget);
        expect(find.text('৳24.7k'), findsOneWidget);
      },
    );

    testWidgets(
      '(h) Handlers filter chips work',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Verified handlers'));
        await tester.pumpAndSettle();

        expect(find.text('Handlers'), findsOneWidget);
        expect(find.text('Dhaka Device Repair Hub'), findsOneWidget);
        expect(find.text('Mirpur Mobile Traders'), findsOneWidget);
        expect(find.text('Formal E-Waste Recycler'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(AppChip),
            matching: find.text('Repair'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Dhaka Device Repair Hub'), findsOneWidget);
        expect(find.text('Uttara Phone Clinic'), findsOneWidget);
        expect(find.text('Mirpur Mobile Traders'), findsNothing);

        await tester.tap(
          find.descendant(
            of: find.byType(AppChip),
            matching: find.text('Scrap'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Formal E-Waste Recycler'), findsOneWidget);
        expect(find.text('Dhaka Device Repair Hub'), findsNothing);
      },
    );
  });
}
