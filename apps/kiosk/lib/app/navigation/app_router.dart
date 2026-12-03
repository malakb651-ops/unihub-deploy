import 'package:material_ui/material_ui.dart';

import '../../core/session/session_scope.dart';
import '../../features/assistant/data/repositories/groq_rag_assistant_repository.dart';
import '../../features/assistant/data/repositories/mock_assistant_repository.dart';
import '../../features/assistant/data/services/windows_tts_voice_service.dart';
import '../../features/assistant/presentation/assistant_conversation_scope.dart';
import '../../features/assistant/presentation/assistant_conversation_store.dart';
import '../../features/assistant/presentation/assistant_feature_flags.dart';
import '../../features/assistant/presentation/assistant_screen.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static const bool _demoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );
  static const Map<String, String> _routeTitles = {
    AppRoutes.idle: 'Idle Mode & Digital Notice Board',
    AppRoutes.authentication: 'Student Authentication',
    AppRoutes.home: 'Main Kiosk Menu',
    AppRoutes.printing: 'PDF Printing',
    AppRoutes.documents: 'Official Documents',
    AppRoutes.assistant: 'UniMind AI & Campus Map',
    AppRoutes.feedback: 'Feedback & Session End',
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.assistant) {
      return MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (context) {
          final appConversationStore = AssistantConversationScope.of(context);
          final conversationStore =
              AssistantFeatureFlags.persistConversationAcrossRoutes
              ? appConversationStore
              : AssistantConversationStore();
          final sessionManager = SessionScope.of(context);

          return AssistantScreen(
            repository: GroqRagAssistantRepository(),
            offlineRepository: MockAssistantRepository(),
            conversationStore: conversationStore,
            voiceService: WindowsTtsVoiceService(),
            isDemoMode: _demoMode,
            initialIsArabic: true,
            // Keep current timing by default; opt in to the longer typing window.
            inactivityTimeout: AssistantFeatureFlags.longerInputTimeout
                ? const Duration(minutes: 2)
                : const Duration(seconds: 90),
            timeoutWarningDuration: AssistantFeatureFlags.longerInputTimeout
                ? const Duration(seconds: 15)
                : const Duration(seconds: 10),
            onBackToMenu: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.home),
            onEndSession: () {
              sessionManager.endSession();
              conversationStore.clearForEndedSession();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.feedback, (_) => false);
            },
            onSessionTimeout: sessionManager.endSession,
          );
        },
      );
    }

    final title = _routeTitles[settings.name];

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => _RoutePlaceholderScreen(
        title: title ?? 'Page Not Found',
        routeName: settings.name ?? AppRoutes.idle,
        isUnknown: title == null,
      ),
    );
  }
}

class _RoutePlaceholderScreen extends StatelessWidget {
  const _RoutePlaceholderScreen({
    required this.title,
    required this.routeName,
    required this.isUnknown,
  });

  final String title;
  final String routeName;
  final bool isUnknown;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UniHub Kiosk')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                isUnknown
                    ? 'The requested route does not exist.'
                    : 'This is a temporary screen placeholder.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(routeName, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
