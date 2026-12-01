import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/responsive_shell.dart';
import 'package:frontend/app/router.dart';

void main() {
  Future<void> pumpAtSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/home');
    await tester.pumpWidget(const TowMaterApp());
    await tester.pumpAndSettle();
  }

  group('ResponsiveShell', () {
    testWidgets('at 390 px width renders full screen with no frame or side panel',
        (WidgetTester tester) async {
      await pumpAtSize(tester, const Size(390, 844));

      expect(find.text('Start assessment'), findsOneWidget);
      expect(
        find.text('Mobile-first demo of the Tow-Mater app'),
        findsNothing,
      );
      expect(find.byType(ClipRRect), findsNothing);
    });

    testWidgets('at 800 px width renders 390x844 phone frame without side panel',
        (WidgetTester tester) async {
      await pumpAtSize(tester, const Size(800, 900));

      expect(find.text('Start assessment'), findsOneWidget);
      expect(
        find.text('Mobile-first demo of the Tow-Mater app'),
        findsNothing,
      );

      final frameContext = tester.element(find.text('Start assessment'));
      expect(
        MediaQuery.sizeOf(frameContext),
        ResponsiveShell.phoneFrameSize,
      );
    });

    testWidgets('at 1440 px width renders 390x844 phone frame and side panel',
        (WidgetTester tester) async {
      await pumpAtSize(tester, const Size(1440, 900));

      expect(find.text('Start assessment'), findsOneWidget);
      expect(find.text('Assess it. Decide. Recover.'), findsAtLeastNWidgets(1));
      expect(
        find.text('Mobile-first demo of the Tow-Mater app'),
        findsOneWidget,
      );
      expect(find.text('Scan'), findsAtLeastNWidgets(1));
      expect(find.text('Diagnose'), findsAtLeastNWidgets(1));
      expect(find.text('Get offers'), findsAtLeastNWidgets(1));

      final frameContext = tester.element(find.text('Start assessment'));
      expect(
        MediaQuery.sizeOf(frameContext),
        ResponsiveShell.phoneFrameSize,
      );
    });
  });
}
