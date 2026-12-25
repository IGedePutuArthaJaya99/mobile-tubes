import 'dart:typed_data';

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    required this.stock,
    this.priceDelta = 0,
  });

  final String id, name;
  final int stock, priceDelta;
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
    this.thumbnail = 'assets/images/products/1g.png',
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

  List<String> get gallery => images.isNotEmpty ? images : [thumbnail];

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
}
