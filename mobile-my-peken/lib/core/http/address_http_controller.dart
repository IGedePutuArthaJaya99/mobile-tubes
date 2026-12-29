import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/addresses/models/address_model.dart';
import 'http_config.dart';

class AddressHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createAddress({
    required String userId,
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    String note = '',
    double latitude = 0,
    double longitude = 0,
    bool isPrimary = false,
    String createdAt = '',
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/addresses"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": userId,
        "label": label,
        "recipientName": recipientName,
        "phone": phone,
        "fullAddress": fullAddress,
        "note": note,
        "latitude": latitude,
        "longitude": longitude,
        "isPrimary": isPrimary,
        "createdAt": createdAt,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data alamat");
    }
  }

  static Future<List<AddressModel>> getAddresses({String? userId}) async {
    final url = (userId != null && userId.isNotEmpty)
        ? "$baseUrl/addresses?userId=$userId"
        : "$baseUrl/addresses";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<AddressModel> listAddress = data
          .map((item) => AddressModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return listAddress;
    } else {
      throw Exception("Gagal memuat data alamat");
    }
  }

  static Future<void> updateAddress(AddressModel address) async {
    final response = await http.put(
      Uri.parse("$baseUrl/addresses/${address.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(address.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data alamat");
    }
  }

  static Future<void> deleteAddress(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/addresses/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data alamat");
    }
  }
}
