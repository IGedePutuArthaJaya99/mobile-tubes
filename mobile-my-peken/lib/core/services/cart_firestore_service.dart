import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/buyer/cart/models/cart_item.dart';

class CartFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('carts');

  Stream<List<CartItem>> watchCart(String userId) => _col.doc(userId).snapshots().map((doc) {
    if (!doc.exists || doc.data() == null) return const [];
    final raw = doc.data()!['items'] as List?;
    if (raw == null) return const [];
    return raw.whereType<Map<String, dynamic>>().map(CartItem.fromMap).toList();
  });

  Future<void> saveCart(String userId, List<CartItem> items) async {
    if (userId.isEmpty) return;
    try {
      await _col.doc(userId).set({
        'userId': userId,
        'items': items.map((i) => i.toMap()).toList(),
      });
    } catch (_) {}
  }
}
