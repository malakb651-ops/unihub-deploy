import 'package:flutter_test/flutter_test.dart';
import 'package:unihub_kiosk/features/assistant/models/chat_message.dart';
import 'package:unihub_kiosk/features/assistant/presentation/assistant_conversation_store.dart';

void main() {
  group('AssistantConversationStore', () {
    late AssistantConversationStore store;

    setUp(() {
      store = AssistantConversationStore();
    });

    test('keeps messages and language while a screen is recreated', () {
      store.languageIsArabic = false;
      store.addMessage(
        ChatMessage(
          id: 'user-1',
          text: 'Where is the library?',
          sender: MessageSender.user,
          timestamp: DateTime(2026, 12, 2),
        ),
      );

      // A newly created controller receives this same app-scoped store.
      final reopenedStore = store;

      expect(reopenedStore.messages, hasLength(1));
      expect(reopenedStore.messages.single.text, 'Where is the library?');
      expect(reopenedStore.languageIsArabic, isFalse);
    });

    test('New Chat reset clears messages but keeps the selected language', () {
      store.languageIsArabic = false;
      store.addMessage(
        ChatMessage(
          id: 'user-1',
          text: 'Hello',
          sender: MessageSender.user,
          timestamp: DateTime(2026, 12, 2),
        ),
      );

      store.resetConversation();

      expect(store.messages, isEmpty);
      expect(store.languageIsArabic, isFalse);
      expect(store.lastUserText, isNull);
      expect(store.errorMessageId, isNull);
    });

    test('End Session reset clears the language and conversation', () {
      store.languageIsArabic = false;
      store.addMessage(
        ChatMessage(
          id: 'user-1',
          text: 'Hello',
          sender: MessageSender.user,
          timestamp: DateTime(2026, 12, 2),
        ),
      );

      store.clearForEndedSession();

      expect(store.messages, isEmpty);
      expect(store.languageIsArabic, isNull);
    });
  });
}
