import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/products/models/product_model.dart';

const int _maxProductPhotoChars = 900000;

class ProductFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _products =>
      FirebaseFirestore.instance.collection('products');

  Stream<QuerySnapshot<Map<String, dynamic>>> getProducts() {
    if (!isReady) return const Stream.empty();
    return _products.snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getProductById(String id) {
    if (!isReady || id.isEmpty) return const Stream.empty();
    return _products.doc(id).snapshots();
  }

  Future<void> createProduct(Product product) async {
    final data = product.toMap();
    _validatePhotoSize(data);
    await _products.add(data);
  }

  Future<void> updateProduct(Product product) async {
    final data = product.toMap();
    _validatePhotoSize(data);
    await _products.doc(product.id).update(data);
  }

  Future<void> updateProductReviews(String id, List<ProductReview> reviews) {
    return _products.doc(id).update({
      'reviews': reviews.map((review) => review.toMap()).toList(),
    });
  }

  Future<void> deleteProduct(String id) {
    return _products.doc(id).delete();
  }

  void _validatePhotoSize(Map<String, dynamic> data) {
    final photoBase64 = (data['thumbnailBase64'] ?? '').toString();
    if (photoBase64.length > _maxProductPhotoChars) {
      throw const FormatException(
        'Ukuran foto produk terlalu besar. Gunakan foto yang lebih kecil.',
      );
    }
  }
}
