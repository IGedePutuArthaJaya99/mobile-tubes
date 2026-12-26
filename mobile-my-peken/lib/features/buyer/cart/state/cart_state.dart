import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/services/cart_firestore_service.dart';
import '../models/cart_item.dart';

class CartState extends ChangeNotifier {
  final _service = CartFirestoreService();
  final List<CartItem> items = [];
  StreamSubscription<List<CartItem>>? _sub;
  String _userId = '';

  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);
  int get totalPrice => items.fold(0, (sum, item) => sum + item.subtotal);

  void bindUser(String userId) {
    _sub?.cancel();
    _sub = null;
    _userId = userId;
    if (userId.isEmpty || !_service.isReady) return;
    _sub = _service.watchCart(userId).listen((remote) {
      items
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
  }

  void _sync() {
    if (_service.isReady && _userId.isNotEmpty) {
      _service.saveCart(_userId, items);
    }
  }

  bool add(CartItem item, {bool replaceStore = false}) {
    if (items.isNotEmpty && items.first.storeName != item.storeName) {
      if (!replaceStore) return false;
      items.clear();
    }
    final idx = items.indexWhere((c) => c.key == item.key);
    if (idx >= 0) {
      final existing = items[idx];
      items[idx] = existing.copyWith(
        qty: existing.qty + item.qty,
        note: item.note ?? existing.note,
      );
    } else {
      items.add(item);
    }
    notifyListeners();
    _sync();
    return true;
  }

  void updateQty(String key, int delta) {
    final idx = items.indexWhere((c) => c.key == key);
    if (idx < 0) return;
    final next = items[idx].qty + delta;
    if (next < 1) return;
    items[idx] = items[idx].copyWith(qty: next);
    notifyListeners();
    _sync();
  }

  void remove(String key) {
    items.removeWhere((c) => c.key == key);
    notifyListeners();
    _sync();
  }

  void clear() {
    items.clear();
    notifyListeners();
    _sync();
  }

  void reset() {
    _sub?.cancel();
    _sub = null;
    _userId = '';
    items.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
