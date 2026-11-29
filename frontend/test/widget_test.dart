import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/app/app.dart';

void main() {
  testWidgets('TowMaterApp renders 4-tab shell', (WidgetTester tester) async {
    await tester.pumpWidget(const TowMaterApp());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Assessments'), findsOneWidget);
    expect(find.text('Marketplace'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
