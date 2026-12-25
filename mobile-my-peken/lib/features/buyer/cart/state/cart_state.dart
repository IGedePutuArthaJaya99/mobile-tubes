import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';

class CartState extends ChangeNotifier {
  final List<CartItem> items = [];

  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);
  int get totalPrice => items.fold(0, (sum, item) => sum + item.subtotal);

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
    return true;
  }

  void updateQty(String key, int delta) {
    final idx = items.indexWhere((c) => c.key == key);
    if (idx < 0) return;
    final next = items[idx].qty + delta;
    if (next < 1) return;
    items[idx] = items[idx].copyWith(qty: next);
    notifyListeners();
  }

  void remove(String key) {
    items.removeWhere((c) => c.key == key);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}
