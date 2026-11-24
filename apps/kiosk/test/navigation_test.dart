import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:unihub_kiosk/app/navigation/app_navigation.dart';
import 'package:unihub_kiosk/app/navigation/app_router.dart';
import 'package:unihub_kiosk/app/navigation/app_routes.dart';

void main() {
  testWidgets('AppNavigation can open and return from a route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  AppNavigation.push(context, AppRoutes.authentication);
                },
                child: const Text('Open Authentication'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Open Authentication'), findsOneWidget);

    await tester.tap(find.text('Open Authentication'));
    await tester.pumpAndSettle();

    expect(find.text('Student Authentication'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Open Authentication'), findsOneWidget);
  });
}
