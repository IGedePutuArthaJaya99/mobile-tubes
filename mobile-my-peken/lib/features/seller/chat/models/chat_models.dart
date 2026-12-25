class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isSeller,
    required this.time,
  });

  final String id, text, time;
  final bool isSeller;
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.name,
    required this.avatar,
    required this.messages,
  });

  final String id, name, avatar;
  final List<ChatMessage> messages;

  String get lastMessage => messages.isEmpty ? '' : messages.last.text;

  ChatThread copyWith({List<ChatMessage>? messages}) => ChatThread(
    id: id,
    name: name,
    avatar: avatar,
    messages: messages ?? this.messages,
  );
}
