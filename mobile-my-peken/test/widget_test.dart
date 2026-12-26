import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_my_peken/app/my_peken_app.dart';

void main() {
  testWidgets('MyPeken app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyPekenApp());
    expect(find.text('MyPeken'), findsOneWidget);
  });
}