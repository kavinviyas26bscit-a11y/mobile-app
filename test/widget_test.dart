import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DativaApp());
    await tester.pumpAndSettle();
    expect(find.text('Dativa'), findsOneWidget);
    expect(find.text('Upcoming activities'), findsOneWidget);
    expect(find.text('Nothing planned yet'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Activities'), findsOneWidget);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Milestones'), findsOneWidget);
  });
}
