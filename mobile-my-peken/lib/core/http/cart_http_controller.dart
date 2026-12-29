import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/buyer/cart/models/cart_item.dart';
import 'http_config.dart';

class CartHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createCartItem({
    required String key,
    required String productId,
    required String title,
    required String thumbnail,
    required int unitPrice,
    required int qty,
    required String storeName,
    String? userId,
    String? variantName,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/carts"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "key": key,
        "productId": productId,
        "title": title,
        "thumbnail": thumbnail,
        "thumbnailBase64": "",
        "unitPrice": unitPrice,
        "qty": qty,
        "storeName": storeName,
        if (userId != null && userId.isNotEmpty) "userId": userId,
        "variantName": variantName ?? "",
        "note": note ?? "",
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data keranjang");
    }
  }

  static Future<List<CartItem>> getCartItems({String? userId}) async {
    final url = (userId != null && userId.isNotEmpty)
        ? "$baseUrl/carts?userId=$userId"
        : "$baseUrl/carts";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<CartItem> listCart = data
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList();
      return listCart;
    } else {
      throw Exception("Gagal memuat data keranjang");
    }
  }

  static Future<void> updateCartItem(CartItem item) async {
    final itemId = (item.id != null && item.id!.isNotEmpty) ? item.id! : item.key;
    final response = await http.put(
      Uri.parse("$baseUrl/carts/$itemId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data keranjang");
    }
  }

  static Future<void> deleteCartItem(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/carts/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data keranjang");
    }
  }
}
