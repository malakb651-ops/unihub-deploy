import 'package:flutter_test/flutter_test.dart';
import 'package:unihub_kiosk/core/session/session_manager.dart';
import 'package:unihub_kiosk/core/session/student_session.dart';

void main() {
  group('SessionManager', () {
    late SessionManager manager;

    setUp(() {
      manager = SessionManager();
    });

    tearDown(() {
      manager.dispose();
    });

    test('starts a student session', () {
      final session = StudentSession(
        studentId: '12345',
        displayName: 'Test Student',
      );

      manager.startSession(session);

      expect(manager.hasActiveSession, isTrue);
      expect(manager.currentSession, same(session));
    });

    test('ends the active session', () {
      final session = StudentSession(
        studentId: '12345',
        displayName: 'Test Student',
      );

      manager.startSession(session);
      manager.endSession();

      expect(manager.hasActiveSession, isFalse);
      expect(manager.currentSession, isNull);
    });

    test('does nothing when ending a nonexistent session', () {
      var notifications = 0;
      manager.addListener(() => notifications++);

      manager.endSession();

      expect(manager.hasActiveSession, isFalse);
      expect(notifications, 0);
    });
  });
}
