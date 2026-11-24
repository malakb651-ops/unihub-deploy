import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:unihub_kiosk/core/session/session_manager.dart';
import 'package:unihub_kiosk/core/session/session_scope.dart';
import 'package:unihub_kiosk/core/session/student_session.dart';

void main() {
  group('SessionScope', () {
    late SessionManager manager;

    setUp(() {
      manager = SessionManager();
    });

    tearDown(() {
      manager.dispose();
    });

    testWidgets('provides the same SessionManager instance', (
      WidgetTester tester,
    ) async {
      SessionManager? providedManager;

      await tester.pumpWidget(
        SessionScope(
          sessionManager: manager,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                providedManager = SessionScope.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(providedManager, same(manager));
    });

    testWidgets('rebuilds when the student session changes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        SessionScope(
          sessionManager: manager,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                final session = SessionScope.of(context).currentSession;

                return Text(session?.displayName ?? 'No active session');
              },
            ),
          ),
        ),
      );

      expect(find.text('No active session'), findsOneWidget);

      manager.startSession(
        StudentSession(studentId: '12345', displayName: 'Test Student'),
      );

      await tester.pump();

      expect(find.text('Test Student'), findsOneWidget);

      manager.endSession();

      await tester.pump();

      expect(find.text('No active session'), findsOneWidget);
    });

    testWidgets('maybeOf returns null when scope is unavailable', (
      WidgetTester tester,
    ) async {
      SessionManager? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = SessionScope.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(result, isNull);
    });
  });
}
