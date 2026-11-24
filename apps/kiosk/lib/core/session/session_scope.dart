import 'package:material_ui/material_ui.dart';

import 'session_manager.dart';

class SessionScope extends InheritedNotifier<SessionManager> {
  const SessionScope({
    super.key,
    required SessionManager sessionManager,
    required super.child,
  }) : super(notifier: sessionManager);

  static SessionManager of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SessionScope>();

    assert(scope != null, 'SessionScope was not found in the widget tree.');

    return scope!.notifier!;
  }

  static SessionManager? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SessionScope>()?.notifier;
  }
}
