import '../../models/assistant_reply.dart';
import '../../models/conversation_turn.dart';

abstract interface class AssistantRepository {
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  });
}
