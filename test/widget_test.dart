import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const DativaApp());
    expect(find.text('Calendar'), findsNWidgets(2));
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Milestones'), findsOneWidget);
  });
}
