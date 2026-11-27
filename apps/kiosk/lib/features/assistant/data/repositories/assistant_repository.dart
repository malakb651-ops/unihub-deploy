import '../../models/assistant_reply.dart';

abstract interface class AssistantRepository {
  Future<AssistantReply> sendMessage(String message);
}
