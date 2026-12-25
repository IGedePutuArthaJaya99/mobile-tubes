import 'package:flutter/foundation.dart';
import '../data/chat_seed.dart';
import '../models/chat_models.dart';

class ChatState extends ChangeNotifier {
  final List<ChatThread> threads = List.of(kSeedChatThreads);

  void sendMessage(String threadId, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final idx = threads.indexWhere((t) => t.id == threadId);
    if (idx < 0) return;
    final now = DateTime.now();
    final hhmm = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final msg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: clean,
      isSeller: true,
      time: hhmm,
    );
    threads[idx] = threads[idx].copyWith(messages: [...threads[idx].messages, msg]);
    notifyListeners();
  }
}
