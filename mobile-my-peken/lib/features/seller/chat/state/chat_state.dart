import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/services/chat_firestore_service.dart';
import '../data/chat_seed.dart';
import '../models/chat_models.dart';

class ChatState extends ChangeNotifier {
  ChatState() {
    if (_service.isReady) _startRealtime();
  }

  final _service = ChatFirestoreService();
  final List<ChatThread> threads = List.of(kSeedChatThreads);
  StreamSubscription<List<ChatThread>>? _sub;

  Future<void> _startRealtime() async {
    await _service.seedIfEmpty(kSeedChatThreads);
    _sub = _service.watchThreads().listen((remote) {
      if (remote.isEmpty) return;
      threads
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
  }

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
    final updated = threads[idx].copyWith(messages: [...threads[idx].messages, msg]);
    threads[idx] = updated;
    notifyListeners();
    if (_service.isReady) _service.saveThread(updated);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
