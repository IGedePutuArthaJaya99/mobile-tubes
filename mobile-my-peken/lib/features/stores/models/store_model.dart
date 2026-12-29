class StoreModel {
  const StoreModel({
    required this.id,
    required this.ownerId,
    required this.ownerUsername,
    required this.namaToko,
    required this.nomorTelepon,
    required this.kabupaten,
    required this.alamatLengkap,
    this.logoBase64 = '',
    this.status = 'active',
    this.suspendType = '',
    this.suspendUntil = '',
    this.suspendReason = '',
    this.createdAt = '',
  });

  final String id, ownerId, ownerUsername, namaToko, nomorTelepon, kabupaten;
  final String alamatLengkap, logoBase64, status, suspendType, suspendUntil;
  final String suspendReason, createdAt;

  bool get isSuspended => status == 'suspended';

  StoreModel copyWith({
    String? ownerId,
    String? ownerUsername,
    String? namaToko,
    String? nomorTelepon,
    String? kabupaten,
    String? alamatLengkap,
    String? logoBase64,
    String? status,
    String? suspendType,
    String? suspendUntil,
    String? suspendReason,
    String? createdAt,
  }) => StoreModel(
    id: id,
    ownerId: ownerId ?? this.ownerId,
    ownerUsername: ownerUsername ?? this.ownerUsername,
    namaToko: namaToko ?? this.namaToko,
    nomorTelepon: nomorTelepon ?? this.nomorTelepon,
    kabupaten: kabupaten ?? this.kabupaten,
    alamatLengkap: alamatLengkap ?? this.alamatLengkap,
    logoBase64: logoBase64 ?? this.logoBase64,
    status: status ?? this.status,
    suspendType: suspendType ?? this.suspendType,
    suspendUntil: suspendUntil ?? this.suspendUntil,
    suspendReason: suspendReason ?? this.suspendReason,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'ownerUsername': ownerUsername,
    'namaToko': namaToko,
    'nomorTelepon': nomorTelepon,
    'kabupaten': kabupaten,
    'alamatLengkap': alamatLengkap,
    'logoBase64': logoBase64,
    'status': status,
    'suspendType': suspendType,
    'suspendUntil': suspendUntil,
    'suspendReason': suspendReason,
    'createdAt': createdAt,
  };

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory StoreModel.fromMap(Map<String, dynamic> map, {String id = ''}) =>
      StoreModel(
        id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
        ownerId: (map['ownerId'] ?? '').toString(),
        ownerUsername: (map['ownerUsername'] ?? '').toString(),
        namaToko: (map['namaToko'] ?? '').toString(),
        nomorTelepon: (map['nomorTelepon'] ?? '').toString(),
        kabupaten: (map['kabupaten'] ?? '').toString(),
        alamatLengkap: (map['alamatLengkap'] ?? '').toString(),
        logoBase64: (map['logoBase64'] ?? '').toString(),
        status: (map['status'] ?? 'active').toString(),
        suspendType: (map['suspendType'] ?? '').toString(),
        suspendUntil: (map['suspendUntil'] ?? '').toString(),
        suspendReason: (map['suspendReason'] ?? '').toString(),
        createdAt: (map['createdAt'] ?? '').toString(),
      );

  factory StoreModel.fromJson(Map<String, dynamic> json) =>
      StoreModel.fromMap(json);
}
