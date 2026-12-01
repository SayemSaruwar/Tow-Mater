import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/responsive_shell.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/theme/app_tokens.dart';

void main() {
  group('Top inset & simulated status bar', () {
    testWidgets(
      'at 1440 px phone frame, screens start at >= 47 + spacing from frame top',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        appRouter.go('/home');
        await tester.pumpWidget(const TowMaterApp());
        await tester.pumpAndSettle();

        expect(find.text('9:41'), findsOneWidget);
        final frameTop = tester.getTopLeft(find.byType(ClipRRect)).dy;

        // Home: TM badge is inside TopSafe + Space.screenMargin (20).
        final homeTop = tester.getTopLeft(find.text('TM').last).dy - frameTop;
        expect(
          homeTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.screenMargin,
          ),
        );

        // Assessments
        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();
        final assessmentsTop =
            tester.getTopLeft(find.text('Your recoveries')).dy - frameTop;
        expect(
          assessmentsTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.screenMargin,
          ),
        );

        // Marketplace
        await tester.tap(find.text('Marketplace'));
        await tester.pumpAndSettle();
        final marketplaceTop =
            tester.getTopLeft(find.text('Open near you')).dy - frameTop;
        expect(
          marketplaceTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.screenMargin,
          ),
        );

        // Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        final profileTop =
            tester.getTopLeft(find.text('Your impact')).dy - frameTop;
        expect(
          profileTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.screenMargin,
          ),
        );

        // Flow screen (New assessment)
        appRouter.go('/assess/new');
        await tester.pumpAndSettle();
        final flowTop =
            tester.getTopLeft(find.text('New assessment')).dy - frameTop;
        expect(
          flowTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.xs,
          ),
        );

        // Receipt screen
        appRouter.go('/orders/TM-1043/receipt');
        await tester.pumpAndSettle();
        final receiptTop =
            tester.getTopLeft(find.text('Recovered')).dy - frameTop;
        expect(
          receiptTop,
          greaterThanOrEqualTo(
            ResponsiveShell.simulatedStatusBarHeight + Space.xs,
          ),
        );
      },
    );

    testWidgets(
      'at 390 px with MediaQuery padding.top = 24, screens start at >= 24 + spacing',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);

        appRouter.go('/home');
        await tester.pumpWidget(const TowMaterApp());
        await tester.pumpAndSettle();

        expect(find.text('9:41'), findsNothing);

        // Home
        expect(
          tester.getTopLeft(find.text('TM')).dy,
          greaterThanOrEqualTo(24 + Space.screenMargin),
        );

        // Assessments
        await tester.tap(find.text('Assessments'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Assessments').first).dy,
          greaterThanOrEqualTo(24 + Space.screenMargin),
        );

        // Marketplace
        await tester.tap(find.text('Marketplace'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Marketplace').first).dy,
          greaterThanOrEqualTo(24 + Space.screenMargin),
        );

        // Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Profile').first).dy,
          greaterThanOrEqualTo(24 + Space.screenMargin),
        );

        // Flow screen
        appRouter.go('/assess/new');
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('New assessment')).dy,
          greaterThanOrEqualTo(24 + Space.xs),
        );

        // Receipt screen
        appRouter.go('/orders/TM-1043/receipt');
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Recovered')).dy,
          greaterThanOrEqualTo(24 + Space.xs),
        );
      },
    );
  });
}
