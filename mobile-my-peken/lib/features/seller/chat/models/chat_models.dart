class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isSeller,
    required this.time,
  });

  final String id, text, time;
  final bool isSeller;

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isSeller,
    String? time,
  }) => ChatMessage(
    id: id ?? this.id,
    text: text ?? this.text,
    isSeller: isSeller ?? this.isSeller,
    time: time ?? this.time,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'text': text,
    'isSeller': isSeller,
    'time': time,
  };

  Map<String, dynamic> toJson() => toMap();

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: (map['id'] ?? '').toString(),
    text: (map['text'] ?? '').toString(),
    isSeller: map['isSeller'] == true || map['isSeller'] == 'true',
    time: (map['time'] ?? '').toString(),
  );

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      ChatMessage.fromMap(json);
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

  ChatThread copyWith({
    String? name,
    String? avatar,
    List<ChatMessage>? messages,
  }) => ChatThread(
    id: id,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    messages: messages ?? this.messages,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'avatar': avatar,
    'messages': messages.map((m) => m.toMap()).toList(),
  };

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory ChatThread.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawMsgs = (map['messages'] as List?)
            ?.whereType<Map>()
            .map((e) => ChatMessage.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        const [];
    return ChatThread(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      avatar: (map['avatar'] ?? 'assets/images/Sakamoto.jpg').toString(),
      messages: rawMsgs,
    );
  }

  factory ChatThread.fromJson(Map<String, dynamic> json) =>
      ChatThread.fromMap(json);
}
