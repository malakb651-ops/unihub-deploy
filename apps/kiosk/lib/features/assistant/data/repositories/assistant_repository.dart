import '../../models/assistant_reply.dart';
import '../../models/conversation_turn.dart';

abstract interface class AssistantRepository {
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  });
}

/// Optional capability for repositories that can abort an in-flight request.
abstract interface class CancellableAssistantRepository
    implements AssistantRepository {
  void cancelPendingRequest();
}

/// Optional lifecycle capability for repositories that own resources.
abstract interface class CloseableAssistantRepository
    implements AssistantRepository {
  void close();
}
