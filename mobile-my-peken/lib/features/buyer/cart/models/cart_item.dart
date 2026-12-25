import 'dart:typed_data';

class CartItem {
  const CartItem({
    required this.key,
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPrice,
    required this.qty,
    required this.storeName,
    this.thumbnailBytes,
    this.variantName,
    this.note,
  });

  final String key, productId, title, thumbnail, storeName;
  final Uint8List? thumbnailBytes;
  final int unitPrice, qty;
  final String? variantName, note;

  int get subtotal => unitPrice * qty;

  CartItem copyWith({int? qty, String? note}) => CartItem(
    key: key,
    productId: productId,
    title: title,
    thumbnail: thumbnail,
    thumbnailBytes: thumbnailBytes,
    unitPrice: unitPrice,
    qty: qty ?? this.qty,
    storeName: storeName,
    variantName: variantName,
    note: note ?? this.note,
  );
}
