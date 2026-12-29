import 'dart:convert';
import 'dart:typed_data';

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class CartItem {
  const CartItem({
    required this.key,
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPrice,
    required this.qty,
    required this.storeName,
    this.id,
    this.userId,
    this.thumbnailBytes,
    this.variantName,
    this.note,
  });

  final String key, productId, title, thumbnail, storeName;
  final String? id, userId;
  final Uint8List? thumbnailBytes;
  final int unitPrice, qty;
  final String? variantName, note;

  int get subtotal => unitPrice * qty;

  CartItem copyWith({String? id, String? userId, int? qty, String? note}) => CartItem(
    id: id ?? this.id,
    userId: userId ?? this.userId,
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

  Map<String, dynamic> toJson() => {
    if (id != null && id!.isNotEmpty) 'id': id,
    if (userId != null && userId!.isNotEmpty) 'userId': userId,
    ...toMap(),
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
      unitPrice: _parseInt(map['unitPrice']),
      qty: _parseInt(map['qty'], 1),
      storeName: (map['storeName'] ?? '').toString(),
      variantName: vName.isNotEmpty ? vName : null,
      note: itemNote.isNotEmpty ? itemNote : null,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final base = CartItem.fromMap({
      ...json,
      'key': (json['key'] ?? json['id'] ?? '').toString(),
    });
    final rawId = (json['id'] ?? '').toString();
    final rawUserId = (json['userId'] ?? '').toString();
    return base.copyWith(
      id: rawId.isNotEmpty ? rawId : null,
      userId: rawUserId.isNotEmpty ? rawUserId : null,
    );
  }
}
