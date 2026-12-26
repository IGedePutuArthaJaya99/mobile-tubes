import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/products/models/product_model.dart';

class ProductFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('products');

  Future<void> seedIfEmpty(List<Product> seeds) async {
    try {
      final snap = await _col.limit(1).get();
      if (snap.docs.isNotEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final p in seeds) {
        batch.set(_col.doc(p.id), p.toMap());
      }
      await batch.commit();
    } catch (_) {}
  }

  Stream<List<Product>> watchProducts() => _col.snapshots().map(
    (snap) => snap.docs.map((d) => Product.fromMap(d.data(), id: d.id)).toList(),
  );

  Future<void> saveProduct(Product product) async {
    try {
      await _col.doc(product.id).set(product.toMap());
    } catch (_) {}
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _col.doc(id).delete();
    } catch (_) {}
  }
}
