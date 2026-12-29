import 'dart:convert';
import 'dart:typed_data';

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _parseDouble(dynamic value, {double fallback = 0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    required this.stock,
    this.priceDelta = 0,
  });

  final String id, name;
  final int stock, priceDelta;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'stock': stock,
    'priceDelta': priceDelta,
  };

  Map<String, dynamic> toJson() => toMap();

  factory ProductVariant.fromMap(Map<String, dynamic> map) => ProductVariant(
    id: (map['id'] ?? '').toString(),
    name: (map['name'] ?? '').toString(),
    stock: _parseInt(map['stock']),
    priceDelta: _parseInt(map['priceDelta']),
  );

  factory ProductVariant.fromJson(Map<String, dynamic> json) =>
      ProductVariant.fromMap(json);
}

class ProductReview {
  const ProductReview({
    required this.reviewerName,
    required this.reviewerEmail,
    required this.rating,
    required this.comment,
    required this.date,
    this.variantName,
  });

  final String reviewerName, reviewerEmail, comment, date;
  final int rating;
  final String? variantName;

  Map<String, dynamic> toMap() => {
    'reviewerName': reviewerName,
    'reviewerEmail': reviewerEmail,
    'rating': rating,
    'comment': comment,
    'date': date,
    'variantName': variantName ?? '',
  };

  Map<String, dynamic> toJson() => toMap();

  factory ProductReview.fromMap(Map<String, dynamic> map) {
    final vName = (map['variantName'] ?? '').toString();
    return ProductReview(
      reviewerName: (map['reviewerName'] ?? '').toString(),
      reviewerEmail: (map['reviewerEmail'] ?? '').toString(),
      rating: _parseInt(map['rating'], fallback: 5),
      comment: (map['comment'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      variantName: vName.isNotEmpty ? vName : null,
    );
  }

  factory ProductReview.fromJson(Map<String, dynamic> json) =>
      ProductReview.fromMap(json);
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating = 4.8,
    this.stock = 10,
    this.brand = 'Peken Bali',
    this.sku = 'MPK-001',
    this.weightGram = 250,
    this.thumbnail = '',
    this.thumbnailBytes,
    this.images = const [],
    this.storeName = 'Peken Bali Official Store',
    this.hook = 'Produk Unggulan MyPeken',
    this.sellQuantity = 50,
    this.variants = const [],
    this.reviews = const [],
    this.isHidden = false,
  });

  final String id, title, description, category, brand, sku, thumbnail, storeName, hook;
  final Uint8List? thumbnailBytes;
  final int price, stock, weightGram, sellQuantity;
  final double rating;
  final List<String> images;
  final List<ProductVariant> variants;
  final List<ProductReview> reviews;
  final bool isHidden;

  List<String> get gallery {
    if (images.isNotEmpty) return images;
    if (thumbnail.isNotEmpty) return [thumbnail];
    return const [''];
  }

  double get averageRating {
    if (reviews.isEmpty) return rating;
    return reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length;
  }

  Product copyWith({
    String? title,
    String? description,
    String? category,
    int? price,
    int? stock,
    String? brand,
    String? sku,
    int? weightGram,
    Uint8List? thumbnailBytes,
    bool clearThumbnailBytes = false,
    List<ProductReview>? reviews,
    bool? isHidden,
  }) => Product(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    price: price ?? this.price,
    rating: rating,
    stock: stock ?? this.stock,
    brand: brand ?? this.brand,
    sku: sku ?? this.sku,
    weightGram: weightGram ?? this.weightGram,
    thumbnail: thumbnail,
    thumbnailBytes: clearThumbnailBytes ? null : (thumbnailBytes ?? this.thumbnailBytes),
    images: images,
    storeName: storeName,
    hook: hook,
    sellQuantity: sellQuantity,
    variants: variants,
    reviews: reviews ?? this.reviews,
    isHidden: isHidden ?? this.isHidden,
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'rating': rating,
    'stock': stock,
    'brand': brand,
    'sku': sku,
    'weightGram': weightGram,
    'thumbnail': thumbnail,
    'thumbnailBase64': thumbnailBytes != null ? base64Encode(thumbnailBytes!) : '',
    'images': images,
    'storeName': storeName,
    'hook': hook,
    'sellQuantity': sellQuantity,
    'variants': variants.map((v) => v.toMap()).toList(),
    'reviews': reviews.map((r) => r.toMap()).toList(),
    'isHidden': isHidden,
  };

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory Product.fromMap(Map<String, dynamic> map, {String id = ''}) {
    Uint8List? decoded;
    final b64 = (map['thumbnailBase64'] ?? '').toString();
    if (b64.isNotEmpty) {
      try {
        decoded = base64Decode(b64);
      } catch (_) {}
    }
    final rawImages = (map['images'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [];
    final rawVariants = (map['variants'] as List?)
            ?.whereType<Map>()
            .map((e) => ProductVariant.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        const [];
    final rawReviews = (map['reviews'] as List?)
            ?.whereType<Map>()
            .map((e) => ProductReview.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        const [];

    return Product(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? 'groceries').toString(),
      price: _parseInt(map['price']),
      rating: _parseDouble(map['rating'], fallback: 4.8),
      stock: _parseInt(map['stock']),
      brand: (map['brand'] ?? 'Peken Bali').toString(),
      sku: (map['sku'] ?? 'MPK-001').toString(),
      weightGram: _parseInt(map['weightGram'], fallback: 250),
      thumbnail: (map['thumbnail'] ?? '').toString(),
      thumbnailBytes: decoded,
      images: rawImages,
      storeName: (map['storeName'] ?? 'Peken Bali Official Store').toString(),
      hook: (map['hook'] ?? 'Produk Unggulan MyPeken').toString(),
      sellQuantity: _parseInt(map['sellQuantity']),
      variants: rawVariants,
      reviews: rawReviews,
      isHidden: map['isHidden'] == true || map['isHidden'] == 'true',
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) => Product.fromMap(json);
}
