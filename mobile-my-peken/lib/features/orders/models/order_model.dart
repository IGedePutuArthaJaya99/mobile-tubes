int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.title,
    this.variantName = '',
    required this.unitPrice,
    required this.qty,
  });

  final String productId, title, variantName;
  final int unitPrice, qty;

  OrderItem copyWith({
    String? productId,
    String? title,
    String? variantName,
    int? unitPrice,
    int? qty,
  }) => OrderItem(
    productId: productId ?? this.productId,
    title: title ?? this.title,
    variantName: variantName ?? this.variantName,
    unitPrice: unitPrice ?? this.unitPrice,
    qty: qty ?? this.qty,
  );

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'title': title,
    'variantName': variantName,
    'unitPrice': unitPrice,
    'qty': qty,
  };

  Map<String, dynamic> toJson() => toMap();

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    productId: (map['productId'] ?? '').toString(),
    title: (map['title'] ?? '').toString(),
    variantName: (map['variantName'] ?? '').toString(),
    unitPrice: _parseInt(map['unitPrice']),
    qty: _parseInt(map['qty'], 1),
  );

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      OrderItem.fromMap(json);
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.storeName,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.serviceFee,
    required this.grandTotal,
    required this.courier,
    required this.payment,
    required this.location,
    this.shippingAddress = const {},
    this.status = 'dibayar_escrow',
    this.createdAt = '',
  });

  final String id, userId, username, storeName;
  final List<OrderItem> items;
  final int subtotal, shippingCost, serviceFee, grandTotal;
  final String courier, payment, location, status, createdAt;
  final Map<String, dynamic> shippingAddress;

  OrderModel copyWith({
    String? userId,
    String? username,
    String? storeName,
    List<OrderItem>? items,
    int? subtotal,
    int? shippingCost,
    int? serviceFee,
    int? grandTotal,
    String? courier,
    String? payment,
    String? location,
    Map<String, dynamic>? shippingAddress,
    String? status,
    String? createdAt,
  }) => OrderModel(
    id: id,
    userId: userId ?? this.userId,
    username: username ?? this.username,
    storeName: storeName ?? this.storeName,
    items: items ?? this.items,
    subtotal: subtotal ?? this.subtotal,
    shippingCost: shippingCost ?? this.shippingCost,
    serviceFee: serviceFee ?? this.serviceFee,
    grandTotal: grandTotal ?? this.grandTotal,
    courier: courier ?? this.courier,
    payment: payment ?? this.payment,
    location: location ?? this.location,
    shippingAddress: shippingAddress ?? this.shippingAddress,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'username': username,
    'storeName': storeName,
    'items': items.map((i) => i.toMap()).toList(),
    'subtotal': subtotal,
    'shippingCost': shippingCost,
    'serviceFee': serviceFee,
    'grandTotal': grandTotal,
    'courier': courier,
    'payment': payment,
    'location': location,
    'shippingAddress': shippingAddress,
    'status': status,
    'createdAt': createdAt,
  };

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory OrderModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawItems = (map['items'] as List?)
            ?.whereType<Map>()
            .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        const <OrderItem>[];
    final rawAddress = map['shippingAddress'];
    final parsedAddress = rawAddress is Map
        ? Map<String, dynamic>.from(rawAddress)
        : const <String, dynamic>{};

    return OrderModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      username: (map['username'] ?? '').toString(),
      storeName: (map['storeName'] ?? '').toString(),
      items: rawItems,
      subtotal: _parseInt(map['subtotal']),
      shippingCost: _parseInt(map['shippingCost']),
      serviceFee: _parseInt(map['serviceFee']),
      grandTotal: _parseInt(map['grandTotal']),
      courier: (map['courier'] ?? '').toString(),
      payment: (map['payment'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      shippingAddress: parsedAddress,
      status: (map['status'] ?? 'dibayar_escrow').toString(),
      createdAt: (map['createdAt'] ?? '').toString(),
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      OrderModel.fromMap(json);
}
