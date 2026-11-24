import 'package:flutter/foundation.dart';

import 'student_session.dart';

class SessionManager extends ChangeNotifier {
  StudentSession? _currentSession;

  StudentSession? get currentSession => _currentSession;

  bool get hasActiveSession => _currentSession != null;

  void startSession(StudentSession session) {
    _currentSession = session;
    notifyListeners();
  }

  void endSession() {
    if (_currentSession == null) {
      return;
    }

    _currentSession = null;
    notifyListeners();
  }
}
