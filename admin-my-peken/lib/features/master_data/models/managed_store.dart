class ManagedStore {
  const ManagedStore({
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

  final String id, ownerId, ownerUsername, namaToko, nomorTelepon, kabupaten, alamatLengkap;
  final String logoBase64, status, suspendType, suspendUntil, suspendReason, createdAt;

  bool get isSuspended => status == 'suspended';

  ManagedStore copyWith({
    String? status,
    String? suspendType,
    String? suspendUntil,
    String? suspendReason,
  }) => ManagedStore(
    id: id,
    ownerId: ownerId,
    ownerUsername: ownerUsername,
    namaToko: namaToko,
    nomorTelepon: nomorTelepon,
    kabupaten: kabupaten,
    alamatLengkap: alamatLengkap,
    logoBase64: logoBase64,
    status: status ?? this.status,
    suspendType: suspendType ?? this.suspendType,
    suspendUntil: suspendUntil ?? this.suspendUntil,
    suspendReason: suspendReason ?? this.suspendReason,
    createdAt: createdAt,
  );

// simpan ke firebase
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

// ambil dari firebase ke objek dart
  factory ManagedStore.fromMap(Map<String, dynamic> map, {String id = ''}) => ManagedStore(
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
}
