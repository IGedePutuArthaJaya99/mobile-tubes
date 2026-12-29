import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/buyer/address/models/user_address.dart';
import '../../features/buyer/cart/models/cart_item.dart';
import '../utils/formatters.dart';

class OrderFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('orders');

  Future<String?> createOrder({
    required String userId,
    required String username,
    required List<CartItem> items,
    required int subtotal,
    required int shippingCost,
    required int serviceFee,
    required int grandTotal,
    required String courier,
    required String payment,
    required String location,
    UserAddress? shippingAddress,
  }) async {
    if (!isReady) return null;
    try {
      final storeName = items.isNotEmpty ? items.first.storeName : '';
      await _col.add({
        'userId': userId,
        'username': username,
        'storeName': storeName,
        'items': items
            .map(
              (i) => {
                'productId': i.productId,
                'title': i.title,
                'variantName': i.variantName ?? '',
                'unitPrice': i.unitPrice,
                'qty': i.qty,
              },
            )
            .toList(),
        'subtotal': subtotal,
        'shippingCost': shippingCost,
        'serviceFee': serviceFee,
        'grandTotal': grandTotal,
        'courier': courier,
        'payment': payment,
        'location': location,
        if (shippingAddress != null) 'shippingAddress': shippingAddress.toMap(),
        'status': 'dibayar_escrow',
        'createdAt': formatNowStamp(),
      });
      return null;
    } catch (_) {
      return 'Gagal mencatat pesanan ke server. Periksa koneksi internet kamu.';
    }
  }
}
