enum MessageSender { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
  });

  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;

  bool get isFromUser => sender == MessageSender.user;
}
