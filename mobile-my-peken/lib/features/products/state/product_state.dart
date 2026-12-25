import 'package:flutter/foundation.dart';
import '../data/product_seed.dart';
import '../models/product_model.dart';

class ProductState extends ChangeNotifier {
  final List<Product> items = buildSeedProducts();

  Product? findById(String id) {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  void add(Product product) {
    items.insert(0, product);
    notifyListeners();
  }

  void update(Product updated) {
    final idx = items.indexWhere((p) => p.id == updated.id);
    if (idx < 0) return;
    items[idx] = updated;
    notifyListeners();
  }

  void toggleHidden(String id) {
    final idx = items.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(isHidden: !items[idx].isHidden);
    notifyListeners();
  }

  void delete(String id) {
    items.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void addReview(String productId, ProductReview review) {
    final idx = items.indexWhere((p) => p.id == productId);
    if (idx < 0) return;
    final current = items[idx];
    items[idx] = current.copyWith(reviews: [review, ...current.reviews]);
    notifyListeners();
  }
}
