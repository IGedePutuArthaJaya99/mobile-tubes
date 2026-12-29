import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/buyer/wallet/models/refund_item.dart';
import '../../features/wallet/models/wallet_models.dart';
import 'http_config.dart';

class WalletHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD Withdrawals (Penarikan Saldo Wallet / E-Money Buyer & Seller)
  static Future<void> createWithdraw({
    required String tanggal,
    required int jumlah,
    required String nomorRekening,
    required String namaBank,
    required String status,
    String role = 'buyer',
    String? alasan,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/withdrawals"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "role": role,
        "tanggal": tanggal,
        "jumlah": jumlah,
        "nomorRekening": nomorRekening,
        "namaBank": namaBank,
        "status": status,
        "alasan": alasan ?? "",
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data penarikan");
    }
  }

  static Future<List<WithdrawRecord>> getWithdrawals({String? role}) async {
    final url = (role != null && role.isNotEmpty)
        ? "$baseUrl/withdrawals?role=$role"
        : "$baseUrl/withdrawals";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<WithdrawRecord> listWithdraw = data
          .map((item) => WithdrawRecord.fromJson(item as Map<String, dynamic>))
          .toList();
      return listWithdraw;
    } else {
      throw Exception("Gagal memuat data penarikan");
    }
  }

  static Future<void> updateWithdraw(WithdrawRecord record, {String? role}) async {
    final response = await http.put(
      Uri.parse("$baseUrl/withdrawals/${record.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(record.toJson(role: role)),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data penarikan");
    }
  }

  static Future<void> deleteWithdraw(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/withdrawals/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data penarikan");
    }
  }

  // CRUD Expenses (Pengeluaran Toko)
  static Future<void> createExpense({
    required String tanggal,
    required String keterangan,
    required int jumlah,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/expenses"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "tanggal": tanggal,
        "keterangan": keterangan,
        "jumlah": jumlah,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data pengeluaran");
    }
  }

  static Future<List<ExpenseItem>> getExpenses() async {
    final response = await http.get(Uri.parse("$baseUrl/expenses"));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<ExpenseItem> listExpense = data
          .map((item) => ExpenseItem.fromJson(item as Map<String, dynamic>))
          .toList();
      return listExpense;
    } else {
      throw Exception("Gagal memuat data pengeluaran");
    }
  }

  static Future<void> updateExpense(ExpenseItem item) async {
    final response = await http.put(
      Uri.parse("$baseUrl/expenses/${item.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data pengeluaran");
    }
  }

  static Future<void> deleteExpense(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/expenses/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data pengeluaran");
    }
  }

  // CRUD Refunds (Refund Masuk Buyer)
  static Future<void> createRefund({
    required String tanggal,
    required String namaProduk,
    required int jumlah,
    required String alasan,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/refunds"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "tanggal": tanggal,
        "namaProduk": namaProduk,
        "jumlah": jumlah,
        "alasan": alasan,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data refund");
    }
  }

  static Future<List<RefundItem>> getRefunds() async {
    final response = await http.get(Uri.parse("$baseUrl/refunds"));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<RefundItem> listRefund = data
          .map((item) => RefundItem.fromJson(item as Map<String, dynamic>))
          .toList();
      return listRefund;
    } else {
      throw Exception("Gagal memuat data refund");
    }
  }

  static Future<void> updateRefund(RefundItem item) async {
    final response = await http.put(
      Uri.parse("$baseUrl/refunds/${item.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data refund");
    }
  }

  static Future<void> deleteRefund(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/refunds/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data refund");
    }
  }
}
