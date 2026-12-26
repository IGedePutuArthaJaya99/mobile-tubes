 import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/seller/chat/models/chat_models.dart';

class ChatFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('chats');

  Future<void> seedIfEmpty(List<ChatThread> seeds) async {
    try {
      final snap = await _col.limit(1).get();
      if (snap.docs.isNotEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final t in seeds) {
        batch.set(_col.doc(t.id), t.toMap());
      }
      await batch.commit();
    } catch (_) {}
  }

  Stream<List<ChatThread>> watchThreads() => _col.snapshots().map(
    (snap) => snap.docs.map((d) => ChatThread.fromMap(d.data(), id: d.id)).toList(),
  );

  Future<void> saveThread(ChatThread thread) async {
    try {
      await _col.doc(thread.id).set(thread.toMap());
    } catch (_) {}
  }
}
