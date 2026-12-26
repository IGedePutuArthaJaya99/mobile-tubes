import 'dart:convert';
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

  Map<String, dynamic> toMap() => {
    'key': key,
    'productId': productId,
    'title': title,
    'thumbnail': thumbnail,
    'thumbnailBase64': thumbnailBytes != null ? base64Encode(thumbnailBytes!) : '',
    'unitPrice': unitPrice,
    'qty': qty,
    'storeName': storeName,
    'variantName': variantName ?? '',
    'note': note ?? '',
  };

  factory CartItem.fromMap(Map<String, dynamic> map) {
    Uint8List? decoded;
    final b64 = (map['thumbnailBase64'] ?? '').toString();
    if (b64.isNotEmpty) {
      try {
        decoded = base64Decode(b64);
      } catch (_) {}
    }
    final vName = (map['variantName'] ?? '').toString();
    final itemNote = (map['note'] ?? '').toString();
    return CartItem(
      key: (map['key'] ?? '').toString(),
      productId: (map['productId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      thumbnail: (map['thumbnail'] ?? 'assets/images/products/1g.png').toString(),
      thumbnailBytes: decoded,
      unitPrice: (map['unitPrice'] as num?)?.toInt() ?? 0,
      qty: (map['qty'] as num?)?.toInt() ?? 1,
      storeName: (map['storeName'] ?? '').toString(),
      variantName: vName.isNotEmpty ? vName : null,
      note: itemNote.isNotEmpty ? itemNote : null,
    );
  }
}
