import 'dart:convert';
import 'dart:typed_data';

enum KycStatus { pending, approved, rejected }

class KycRequest {
  const KycRequest({
    required this.id,
    required this.userId,
    required this.ownerUsername,
    required this.namaToko,
    required this.nomorTelepon,
    required this.deskripsiToko,
    required this.nik,
    required this.bank,
    required this.nomorRekening,
    required this.namaPemilik,
    required this.kabupaten,
    required this.alamatLengkap,
    this.provinsi = 'Provinsi Bali',
    this.logoBase64 = '',
    this.ktpBase64 = '',
    this.selfieBase64 = '',
    this.status = KycStatus.pending,
    this.rejectionReason = '',
    this.createdAt = '',
  });

  final String id, userId, ownerUsername;
  final String namaToko, nomorTelepon, deskripsiToko, nik, bank, nomorRekening;
  final String namaPemilik, kabupaten, alamatLengkap, provinsi;
  final String logoBase64, ktpBase64, selfieBase64;
  final KycStatus status;
  final String rejectionReason, createdAt;

// ubah teks dari firebase jadi gambar
  Uint8List? decodeImage(String raw) {
    if (raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

// salinan objek baru
  KycRequest copyWith({KycStatus? status, String? rejectionReason}) => KycRequest(
    id: id,
    userId: userId,
    ownerUsername: ownerUsername,
    namaToko: namaToko,
    nomorTelepon: nomorTelepon,
    deskripsiToko: deskripsiToko,
    nik: nik,
    bank: bank,
    nomorRekening: nomorRekening,
    namaPemilik: namaPemilik,
    kabupaten: kabupaten,
    alamatLengkap: alamatLengkap,
    provinsi: provinsi,
    logoBase64: logoBase64,
    ktpBase64: ktpBase64,
    selfieBase64: selfieBase64,
    status: status ?? this.status,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    createdAt: createdAt,
  );

// objek to firebase
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'ownerUsername': ownerUsername,
    'namaToko': namaToko,
    'nomorTelepon': nomorTelepon,
    'deskripsiToko': deskripsiToko,
    'nik': nik,
    'bank': bank,
    'nomorRekening': nomorRekening,
    'namaPemilik': namaPemilik,
    'kabupaten': kabupaten,
    'alamatLengkap': alamatLengkap,
    'provinsi': provinsi,
    'logoBase64': logoBase64,
    'ktpBase64': ktpBase64,
    'selfieBase64': selfieBase64,
    'status': status.name,
    'rejectionReason': rejectionReason,
    'createdAt': createdAt,
  };

//  dari firebase ke objek
  factory KycRequest.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawStatus = (map['status'] ?? 'pending').toString();
    final parsed = KycStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => KycStatus.pending,
    );
    return KycRequest(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      ownerUsername: (map['ownerUsername'] ?? '').toString(),
      namaToko: (map['namaToko'] ?? '').toString(),
      nomorTelepon: (map['nomorTelepon'] ?? '').toString(),
      deskripsiToko: (map['deskripsiToko'] ?? '').toString(),
      nik: (map['nik'] ?? '').toString(),
      bank: (map['bank'] ?? '').toString(),
      nomorRekening: (map['nomorRekening'] ?? '').toString(),
      namaPemilik: (map['namaPemilik'] ?? '').toString(),
      kabupaten: (map['kabupaten'] ?? '').toString(),
      alamatLengkap: (map['alamatLengkap'] ?? '').toString(),
      provinsi: (map['provinsi'] ?? 'Provinsi Bali').toString(),
      logoBase64: (map['logoBase64'] ?? '').toString(),
      ktpBase64: (map['ktpBase64'] ?? '').toString(),
      selfieBase64: (map['selfieBase64'] ?? '').toString(),
      status: parsed,
      rejectionReason: (map['rejectionReason'] ?? '').toString(),
      createdAt: (map['createdAt'] ?? '').toString(),
    );
  }
}
