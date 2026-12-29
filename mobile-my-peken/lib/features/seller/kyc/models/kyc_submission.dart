import '../../../../core/utils/image_picker_helper.dart';

enum KycStatus { draft, pending, approved, rejected }

class KycSubmission {
  const KycSubmission({
    this.id = '',
    this.userId = '',
    this.ownerUsername = '',
    required this.namaToko,
    required this.nomorTelepon,
    required this.deskripsiToko,
    required this.nik,
    required this.bank,
    required this.nomorRekening,
    required this.namaPemilik,
    required this.kabupaten,
    required this.alamatLengkap,
    this.logoImage,
    this.ktpImage,
    this.selfieImage,
    this.provinsi = 'Provinsi Bali',
    this.status = KycStatus.pending,
    this.rejectionReason = '',
    this.createdAt = '',
  });

  final String id, userId, ownerUsername;
  final String namaToko, nomorTelepon, deskripsiToko, nik, bank, nomorRekening;
  final String namaPemilik, kabupaten, alamatLengkap, provinsi;
  final PickedImageData? logoImage, ktpImage, selfieImage;
  final KycStatus status;
  final String rejectionReason, createdAt;

  bool get isSubmitted => status != KycStatus.draft;
  bool get isApproved => status == KycStatus.approved;
  bool get isRejected => status == KycStatus.rejected;

  KycSubmission copyWith({
    String? id,
    String? userId,
    String? ownerUsername,
    String? namaToko,
    String? nomorTelepon,
    String? deskripsiToko,
    String? nik,
    String? bank,
    String? nomorRekening,
    String? namaPemilik,
    String? kabupaten,
    String? alamatLengkap,
    String? provinsi,
    KycStatus? status,
    String? rejectionReason,
  }) => KycSubmission(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    ownerUsername: ownerUsername ?? this.ownerUsername,
    namaToko: namaToko ?? this.namaToko,
    nomorTelepon: nomorTelepon ?? this.nomorTelepon,
    deskripsiToko: deskripsiToko ?? this.deskripsiToko,
    nik: nik ?? this.nik,
    bank: bank ?? this.bank,
    nomorRekening: nomorRekening ?? this.nomorRekening,
    namaPemilik: namaPemilik ?? this.namaPemilik,
    kabupaten: kabupaten ?? this.kabupaten,
    alamatLengkap: alamatLengkap ?? this.alamatLengkap,
    logoImage: logoImage,
    ktpImage: ktpImage,
    selfieImage: selfieImage,
    provinsi: provinsi ?? this.provinsi,
    status: status ?? this.status,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    createdAt: createdAt,
  );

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
    'logoBase64': logoImage?.toBase64() ?? '',
    'ktpBase64': ktpImage?.toBase64() ?? '',
    'selfieBase64': selfieImage?.toBase64() ?? '',
    'status': status.name,
    'rejectionReason': rejectionReason,
    'createdAt': createdAt,
  };

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory KycSubmission.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final statusName = (map['status'] ?? 'pending').toString();
    final parsedStatus = KycStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => KycStatus.pending,
    );
    return KycSubmission(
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
      logoImage: PickedImageData.fromBase64(map['logoBase64']?.toString(), fileName: 'logo.jpg'),
      ktpImage: PickedImageData.fromBase64(map['ktpBase64']?.toString(), fileName: 'ktp.jpg'),
      selfieImage: PickedImageData.fromBase64(
        map['selfieBase64']?.toString(),
        fileName: 'selfie.jpg',
      ),
      status: parsedStatus,
      rejectionReason: (map['rejectionReason'] ?? '').toString(),
      createdAt: (map['createdAt'] ?? '').toString(),
    );
  }

  factory KycSubmission.fromJson(Map<String, dynamic> json) =>
      KycSubmission.fromMap(json);
}
