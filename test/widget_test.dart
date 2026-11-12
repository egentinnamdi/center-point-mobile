import 'package:center_point_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen renders brand identity and navigates to Welcome',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CenterPointApp());

    expect(find.text('Center Point'), findsOneWidget);
    expect(find.text('Smart banking for every Nigerian'), findsOneWidget);
    expect(find.text('CBN Licensed  •  NDIC Insured'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
  });
}
