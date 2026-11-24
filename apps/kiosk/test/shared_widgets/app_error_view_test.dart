import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:unihub_kiosk/shared/widgets/app_error_view.dart';

void main() {
  group('AppErrorView', () {
    testWidgets('displays error title and message', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppErrorView(
              title: 'Connection Error',
              message: 'Unable to connect to the server.',
            ),
          ),
        ),
      );

      expect(find.text('Connection Error'), findsOneWidget);
      expect(find.text('Unable to connect to the server.'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('calls retry callback when pressed', (
      WidgetTester tester,
    ) async {
      var retryCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppErrorView(
              message: 'Something went wrong.',
              onRetry: () {
                retryCalled = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(retryCalled, isTrue);
    });
  });
}
