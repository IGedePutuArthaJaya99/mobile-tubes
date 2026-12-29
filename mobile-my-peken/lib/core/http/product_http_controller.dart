import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/products/models/product_model.dart';
import 'http_config.dart';

class ProductHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createProduct({
    required String title,
    required String description,
    required String category,
    required int price,
    int stock = 10,
    String brand = 'Peken Bali',
    String sku = 'MPK-001',
    int weightGram = 250,
    String thumbnail = 'assets/images/products/1g.png',
    String storeName = 'Peken Bali Official Store',
    String hook = 'Produk Unggulan MyPeken',
    bool isHidden = false,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/products"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "description": description,
        "category": category,
        "price": price,
        "rating": 4.8,
        "stock": stock,
        "brand": brand,
        "sku": sku,
        "weightGram": weightGram,
        "thumbnail": thumbnail,
        "thumbnailBase64": "",
        "images": <String>[],
        "storeName": storeName,
        "hook": hook,
        "sellQuantity": 0,
        "variants": <Map<String, dynamic>>[],
        "reviews": <Map<String, dynamic>>[],
        "isHidden": isHidden,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data produk");
    }
  }

  static Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse("$baseUrl/products"));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<Product> listProduct = data
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
      return listProduct;
    } else {
      throw Exception("Gagal memuat data produk");
    }
  }

  static Future<void> updateProduct(Product product) async {
    final response = await http.put(
      Uri.parse("$baseUrl/products/${product.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data produk");
    }
  }

  static Future<void> deleteProduct(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/products/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data produk");
    }
  }
}
