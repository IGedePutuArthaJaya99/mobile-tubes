import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/orders/models/order_model.dart';
import 'http_config.dart';

class OrderHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createOrder({
    required String userId,
    required String username,
    required String storeName,
    required List<OrderItem> items,
    required int subtotal,
    required int shippingCost,
    required int serviceFee,
    required int grandTotal,
    required String courier,
    required String payment,
    required String location,
    Map<String, dynamic> shippingAddress = const {},
    String status = 'dibayar_escrow',
    String createdAt = '',
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/orders"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": userId,
        "username": username,
        "storeName": storeName,
        "items": items.map((i) => i.toJson()).toList(),
        "subtotal": subtotal,
        "shippingCost": shippingCost,
        "serviceFee": serviceFee,
        "grandTotal": grandTotal,
        "courier": courier,
        "payment": payment,
        "location": location,
        "shippingAddress": shippingAddress,
        "status": status,
        "createdAt": createdAt,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data order");
    }
  }

  static Future<List<OrderModel>> getOrders({String? userId}) async {
    final url = (userId != null && userId.isNotEmpty)
        ? "$baseUrl/orders?userId=$userId"
        : "$baseUrl/orders";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<OrderModel> listOrder = data
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return listOrder;
    } else {
      throw Exception("Gagal memuat data order");
    }
  }

  static Future<void> updateOrder(OrderModel order) async {
    final response = await http.put(
      Uri.parse("$baseUrl/orders/${order.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(order.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data order");
    }
  }

  static Future<void> deleteOrder(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/orders/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data order");
    }
  }
}
