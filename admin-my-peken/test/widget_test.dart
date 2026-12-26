import 'package:admin_my_peken/app/admin_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Admin app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminMyPekenApp());
    expect(find.text('MyPeken'), findsOneWidget);
  });
}