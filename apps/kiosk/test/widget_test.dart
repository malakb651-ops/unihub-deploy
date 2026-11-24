import 'package:flutter_test/flutter_test.dart';
import 'package:unihub_kiosk/app/app.dart';

void main() {
  testWidgets('UniHub Kiosk displays its home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UniHubKioskApp());

    expect(find.text('UniHub Kiosk'), findsOneWidget);
  });
}
