import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/product_firestore_service.dart';
import '../data/product_seed.dart';
import '../models/product_model.dart';

class ProductState extends ChangeNotifier {
  ProductState() {
    if (_service.isReady) _startRealtime();
  }

  final _service = ProductFirestoreService();
  final List<Product> items = buildSeedProducts();
  StreamSubscription<List<Product>>? _sub;

  Future<void> _startRealtime() async {
    await _service.seedIfEmpty(buildSeedProducts());
    _sub = _service.watchProducts().listen((remote) {
      if (remote.isEmpty) return;
      items
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
  }

  Product? findById(String id) {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  void add(Product product) {
    items.insert(0, product);
    notifyListeners();
    if (_service.isReady) _service.saveProduct(product);
  }

  void update(Product updated) {
    final idx = items.indexWhere((p) => p.id == updated.id);
    if (idx < 0) return;
    items[idx] = updated;
    notifyListeners();
    if (_service.isReady) _service.saveProduct(updated);
  }

  void toggleHidden(String id) {
    final idx = items.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    final updated = items[idx].copyWith(isHidden: !items[idx].isHidden);
    items[idx] = updated;
    notifyListeners();
    if (_service.isReady) _service.saveProduct(updated);
  }

  void delete(String id) {
    items.removeWhere((p) => p.id == id);
    notifyListeners();
    if (_service.isReady) _service.deleteProduct(id);
  }

  void addReview(String productId, ProductReview review) {
    final idx = items.indexWhere((p) => p.id == productId);
    if (idx < 0) return;
    final current = items[idx];
    final updated = current.copyWith(reviews: [review, ...current.reviews]);
    items[idx] = updated;
    notifyListeners();
    if (_service.isReady) _service.saveProduct(updated);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
