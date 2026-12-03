import 'package:material_ui/material_ui.dart';

import '../core/session/session_manager.dart';
import '../core/session/session_scope.dart';
import '../core/theme/app_theme.dart';
import '../features/assistant/presentation/assistant_conversation_scope.dart';
import '../features/assistant/presentation/assistant_conversation_store.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';

const bool _launchUniMindDirectly = bool.fromEnvironment(
  'UNIMIND_ONLY',
  defaultValue: false,
);

class UniHubKioskApp extends StatefulWidget {
  const UniHubKioskApp({super.key});

  @override
  State<UniHubKioskApp> createState() => _UniHubKioskAppState();
}

class _UniHubKioskAppState extends State<UniHubKioskApp> {
  late final SessionManager _sessionManager;
  late final AssistantConversationStore _assistantConversationStore;

  @override
  void initState() {
    super.initState();
    _sessionManager = SessionManager();
    _assistantConversationStore = AssistantConversationStore();
  }

  @override
  void dispose() {
    _sessionManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AssistantConversationScope(
      store: _assistantConversationStore,
      child: SessionScope(
        sessionManager: _sessionManager,
        child: MaterialApp(
          title: 'UniHub Kiosk',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          initialRoute: _launchUniMindDirectly
              ? AppRoutes.assistant
              : AppRoutes.idle,
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}
