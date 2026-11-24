import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:unihub_kiosk/app/navigation/app_navigation.dart';
import 'package:unihub_kiosk/app/navigation/app_router.dart';
import 'package:unihub_kiosk/app/navigation/app_routes.dart';

void main() {
  group('AppNavigation', () {
    testWidgets('can open and return from a route', (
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

      await tester.tap(find.text('Open Authentication'));
      await tester.pumpAndSettle();

      expect(find.text('Student Authentication'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Open Authentication'), findsOneWidget);
    });

    testWidgets('can replace the current route', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  AppNavigation.replace(context, AppRoutes.authentication);
                },
                child: const Text('Replace Route'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Replace Route'));
      await tester.pumpAndSettle();

      expect(find.text('Student Authentication'), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);
    });

    testWidgets('can reset navigation to idle screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          initialRoute: AppRoutes.authentication,
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.authentication) {
              return MaterialPageRoute<dynamic>(
                settings: settings,
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        AppNavigation.resetToIdle(context);
                      },
                      child: const Text('Reset Session'),
                    ),
                  ),
                ),
              );
            }

            return AppRouter.onGenerateRoute(settings);
          },
        ),
      );

      await tester.tap(find.text('Reset Session'));
      await tester.pumpAndSettle();

      expect(find.text('Idle Mode & Digital Notice Board'), findsOneWidget);
    });

    testWidgets('displays Page Not Found for unknown routes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/unknown');
                },
                child: const Text('Open Unknown Route'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Unknown Route'));
      await tester.pumpAndSettle();

      expect(find.text('Page Not Found'), findsOneWidget);

      expect(find.text('The requested route does not exist.'), findsOneWidget);
    });
  });
}
