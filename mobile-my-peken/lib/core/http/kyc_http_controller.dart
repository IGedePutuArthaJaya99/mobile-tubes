import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/seller/kyc/models/kyc_submission.dart';
import 'http_config.dart';

class KycHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createKyc({
    required String userId,
    required String ownerUsername,
    required String namaToko,
    required String nomorTelepon,
    required String deskripsiToko,
    required String nik,
    required String bank,
    required String nomorRekening,
    required String namaPemilik,
    required String kabupaten,
    required String alamatLengkap,
    String provinsi = 'Provinsi Bali',
    String logoBase64 = '',
    String ktpBase64 = '',
    String selfieBase64 = '',
    String status = 'pending',
    String rejectionReason = '',
    String createdAt = '',
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/kyc_submissions"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": userId,
        "ownerUsername": ownerUsername,
        "namaToko": namaToko,
        "nomorTelepon": nomorTelepon,
        "deskripsiToko": deskripsiToko,
        "nik": nik,
        "bank": bank,
        "nomorRekening": nomorRekening,
        "namaPemilik": namaPemilik,
        "kabupaten": kabupaten,
        "alamatLengkap": alamatLengkap,
        "provinsi": provinsi,
        "logoBase64": logoBase64,
        "ktpBase64": ktpBase64,
        "selfieBase64": selfieBase64,
        "status": status,
        "rejectionReason": rejectionReason,
        "createdAt": createdAt,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data kyc");
    }
  }

  static Future<List<KycSubmission>> getKycSubmissions({String? userId}) async {
    final url = (userId != null && userId.isNotEmpty)
        ? "$baseUrl/kyc_submissions?userId=$userId"
        : "$baseUrl/kyc_submissions";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<KycSubmission> listKyc = data
          .map((item) => KycSubmission.fromJson(item as Map<String, dynamic>))
          .toList();
      return listKyc;
    } else {
      throw Exception("Gagal memuat data kyc");
    }
  }

  static Future<void> updateKyc(KycSubmission kyc) async {
    final response = await http.put(
      Uri.parse("$baseUrl/kyc_submissions/${kyc.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(kyc.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data kyc");
    }
  }

  static Future<void> deleteKyc(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/kyc_submissions/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data kyc");
    }
  }
}
