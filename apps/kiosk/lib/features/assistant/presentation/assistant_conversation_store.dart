import '../models/assistant_reply.dart';
import '../models/chat_message.dart';

/// In-memory conversation state owned by the application, not the screen.
/// It survives navigation away from UniMind but is cleared for privacy when
/// the student starts a new chat or ends the kiosk session.
class AssistantConversationStore {
  final List<ChatMessage> _messages = [];
  final Map<String, AssistantReply> _repliesByMessageId = {};

  bool? languageIsArabic;
  String? lastUserText;
  String? errorMessageId;

  List<ChatMessage> get messages => _messages;
  Map<String, AssistantReply> get repliesByMessageId => _repliesByMessageId;

  AssistantReply? get lastReply {
    for (final message in _messages.reversed) {
      if (!message.isFromUser) {
        final reply = _repliesByMessageId[message.id];
        if (reply != null) return reply;
      }
    }
    return null;
  }

  void addMessage(ChatMessage message) {
    _messages.add(message);
  }

  void setReply(String messageId, AssistantReply reply) {
    _repliesByMessageId[messageId] = reply;
  }

  void removeMessage(String messageId) {
    _messages.removeWhere((message) => message.id == messageId);
    _repliesByMessageId.remove(messageId);
  }

  void resetConversation() {
    _messages.clear();
    _repliesByMessageId.clear();
    lastUserText = null;
    errorMessageId = null;
  }

  /// Fully clears the store when a student session ends.
  void clearForEndedSession() {
    resetConversation();
    languageIsArabic = null;
  }
}
