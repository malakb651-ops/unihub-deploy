enum ConversationRole { user, assistant }

class ConversationTurn {
  const ConversationTurn({
    required this.role,
    required this.content,
  });

  final ConversationRole role;
  final String content;
}