import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/auth/models/user_account.dart';
import 'http_config.dart';

class AccountHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createAccount({
    required String username,
    required String email,
    String phone = '',
    String photoUrl = '',
    String provider = 'password',
    bool isSeller = false,
    String status = 'active',
    String createdAt = '',
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/users"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "usernameLower": username.trim().toLowerCase(),
        "email": email.trim().toLowerCase(),
        "phone": phone,
        "photoUrl": photoUrl,
        "provider": provider,
        "isSeller": isSeller,
        "status": status,
        "suspendType": "",
        "suspendUntil": "",
        "suspendReason": "",
        "createdAt": createdAt,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data akun");
    }
  }

  static Future<List<UserAccount>> getAccounts({String? usernameLower}) async {
    final cleanLower = usernameLower?.trim().toLowerCase() ?? '';
    final url = cleanLower.isNotEmpty
        ? "$baseUrl/users?usernameLower=$cleanLower"
        : "$baseUrl/users";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<UserAccount> listAccount = data
          .map((item) => UserAccount.fromJson(item as Map<String, dynamic>))
          .toList();
      return listAccount;
    } else {
      throw Exception("Gagal memuat data akun");
    }
  }

  static Future<void> updateAccount(UserAccount account) async {
    final response = await http.put(
      Uri.parse("$baseUrl/users/${account.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(account.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data akun");
    }
  }

  static Future<void> deleteAccount(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/users/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data akun");
    }
  }
}
