import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/stores/models/store_model.dart';
import 'http_config.dart';

class StoreHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createStore({
    required String ownerId,
    required String ownerUsername,
    required String namaToko,
    required String nomorTelepon,
    required String kabupaten,
    required String alamatLengkap,
    String logoBase64 = '',
    String status = 'active',
    String suspendType = '',
    String suspendUntil = '',
    String suspendReason = '',
    String createdAt = '',
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/stores"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "ownerId": ownerId,
        "ownerUsername": ownerUsername,
        "namaToko": namaToko,
        "nomorTelepon": nomorTelepon,
        "kabupaten": kabupaten,
        "alamatLengkap": alamatLengkap,
        "logoBase64": logoBase64,
        "status": status,
        "suspendType": suspendType,
        "suspendUntil": suspendUntil,
        "suspendReason": suspendReason,
        "createdAt": createdAt,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data store");
    }
  }

  static Future<List<StoreModel>> getStores({String? ownerId}) async {
    final url = (ownerId != null && ownerId.isNotEmpty)
        ? "$baseUrl/stores?ownerId=$ownerId"
        : "$baseUrl/stores";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<StoreModel> listStore = data
          .map((item) => StoreModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return listStore;
    } else {
      throw Exception("Gagal memuat data store");
    }
  }

  static Future<void> updateStore(StoreModel store) async {
    final response = await http.put(
      Uri.parse("$baseUrl/stores/${store.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(store.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data store");
    }
  }

  static Future<void> deleteStore(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/stores/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data store");
    }
  }
}
