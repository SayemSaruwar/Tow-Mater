import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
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

  void expectUnscaledFrame(
    WidgetTester tester,
    Size expectedSize, {
    bool allowFittedBox = false,
  }) {
    final frameContext = tester.element(find.text('Start assessment'));
    expect(MediaQuery.sizeOf(frameContext), expectedSize);

    final frameClip = find
        .ancestor(
          of: find.text('Start assessment'),
          matching: find.byType(ClipRRect),
        )
        .last;
    // ClipRRect sits inside the 1 px frame border on each side.
    expect(
      tester.getSize(frameClip),
      Size(expectedSize.width - 2, expectedSize.height - 2),
    );

    final transformAncestors = tester.widgetList<Transform>(
      find.ancestor(of: frameClip, matching: find.byType(Transform)),
    );
    for (final transform in transformAncestors) {
      expect(transform.transform.storage[0], closeTo(1.0, 0.001));
      expect(transform.transform.storage[5], closeTo(1.0, 0.001));
    }
    if (!allowFittedBox) {
      expect(
        find.ancestor(of: frameClip, matching: find.byType(FittedBox)),
        findsNothing,
      );
    }
  }

  group('ResponsiveShell', () {
    testWidgets(
      'at 390x844 renders full screen with no frame, no compact header, and no panels',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(390, 844));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsNothing);
        expect(find.text('How the decision works'), findsNothing);
        expect(find.text("WHY IT'S DIFFERENT"), findsNothing);
        expect(find.byType(ClipRRect), findsNothing);
      },
    );

    testWidgets(
      'at 800x900 renders unscaled 370x768 phone frame with compact header and no panels',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(800, 900));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsNothing);
        expect(find.text('How the decision works'), findsNothing);
        expect(
          find.text('Assess it. Decide. Recover.'),
          findsAtLeastNWidgets(2),
        );
        expectUnscaledFrame(tester, const Size(370, 768));
      },
    );

    testWidgets(
      'at 1100x800 renders unscaled 370x668 phone frame with compact header and no panels',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(1100, 800));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsNothing);
        expect(find.text('How the decision works'), findsNothing);
        expect(
          find.text('Assess it. Decide. Recover.'),
          findsAtLeastNWidgets(2),
        );
        expectUnscaledFrame(tester, const Size(370, 668));
      },
    );

    testWidgets(
      'at 1307x693 scales the page down so phone frame holds 370x880 logical size without scrolling',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(1307, 693));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsOneWidget);
        expect(find.text('How the decision works'), findsOneWidget);
        expect(find.text('Recent assessments'), findsOneWidget);

        final frameContext = tester.element(find.text('Start assessment'));
        expect(MediaQuery.sizeOf(frameContext), const Size(370, 880));
        expect(
          find.ancestor(
            of: find.byType(Row).first,
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'at 1440x900 renders both panels, phone frame at 370x876 logical size',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(1440, 900));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsOneWidget);
        expect(find.text('How the decision works'), findsOneWidget);
        expect(find.text("WHY IT'S DIFFERENT"), findsOneWidget);
        expect(find.text('The decision layer before handoff'), findsOneWidget);
        expect(
          find.text('Only simulated or hard-coded data is used in this demo.'),
          findsOneWidget,
        );
        expect(find.text('9:41'), findsOneWidget);
        expectUnscaledFrame(tester, const Size(370, 876), allowFittedBox: true);
      },
    );

    testWidgets(
      'at 1920x1080 caps unscaled phone frame height at 880 (370x880)',
      (WidgetTester tester) async {
        await pumpAtSize(tester, const Size(1920, 1080));

        expect(find.text('Start assessment'), findsOneWidget);
        expect(find.text('How it works'), findsOneWidget);
        expect(find.text('How the decision works'), findsOneWidget);
        expectUnscaledFrame(tester, const Size(370, 880), allowFittedBox: true);
      },
    );
  });
}
