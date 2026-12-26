class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isSeller,
    required this.time,
  });

  final String id, text, time;
  final bool isSeller;

  Map<String, dynamic> toMap() => {
    'id': id,
    'text': text,
    'isSeller': isSeller,
    'time': time,
  };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: (map['id'] ?? '').toString(),
    text: (map['text'] ?? '').toString(),
    isSeller: map['isSeller'] == true,
    time: (map['time'] ?? '').toString(),
  );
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

  Map<String, dynamic> toMap() => {
    'name': name,
    'avatar': avatar,
    'messages': messages.map((m) => m.toMap()).toList(),
  };

  factory ChatThread.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawMsgs = (map['messages'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(ChatMessage.fromMap)
            .toList() ??
        const [];
    return ChatThread(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      avatar: (map['avatar'] ?? 'assets/images/Sakamoto.jpg').toString(),
      messages: rawMsgs,
    );
  }
}
