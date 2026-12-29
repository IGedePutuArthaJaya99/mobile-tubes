class UserAccount {
  const UserAccount({
    required this.id,
    required this.username,
    required this.email,
    this.phone = '',
    this.photoUrl = '',
    this.provider = 'password',
    this.isSeller = false,
    this.status = 'active',
    this.suspendType = '',
    this.suspendUntil = '',
    this.suspendReason = '',
    this.createdAt = '',
  });

  final String id, username, email, phone, photoUrl, provider;
  final bool isSeller;
  final String status, suspendType, suspendUntil, suspendReason, createdAt;

  String get usernameLower => username.trim().toLowerCase();
  bool get isGoogleAccount => provider == 'google';
  String get roleLabel => isSeller ? 'Pembeli & Penjual' : 'Pembeli';
  bool get isSuspended => status == 'suspended';

  UserAccount copyWith({
    String? username,
    String? email,
    String? phone,
    String? photoUrl,
    String? provider,
    bool? isSeller,
    String? status,
    String? suspendType,
    String? suspendUntil,
    String? suspendReason,
  }) => UserAccount(
    id: id,
    username: username ?? this.username,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    photoUrl: photoUrl ?? this.photoUrl,
    provider: provider ?? this.provider,
    isSeller: isSeller ?? this.isSeller,
    status: status ?? this.status,
    suspendType: suspendType ?? this.suspendType,
    suspendUntil: suspendUntil ?? this.suspendUntil,
    suspendReason: suspendReason ?? this.suspendReason,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'username': username,
    'usernameLower': usernameLower,
    'email': email,
    'phone': phone,
    'photoUrl': photoUrl,
    'provider': provider,
    'isSeller': isSeller,
    'status': status,
    'suspendType': suspendType,
    'suspendUntil': suspendUntil,
    'suspendReason': suspendReason,
    'createdAt': createdAt,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    ...toMap(),
    'usernameLower': usernameLower,
  };

  factory UserAccount.fromMap(Map<String, dynamic> map, {String id = ''}) => UserAccount(
    id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
    username: (map['username'] ?? '').toString(),
    email: (map['email'] ?? '').toString(),
    phone: (map['phone'] ?? '').toString(),
    photoUrl: (map['photoUrl'] ?? '').toString(),
    provider: (map['provider'] ?? 'password').toString(),
    isSeller: map['isSeller'] == true || map['isSeller'] == 'true',
    status: (map['status'] ?? 'active').toString(),
    suspendType: (map['suspendType'] ?? '').toString(),
    suspendUntil: (map['suspendUntil'] ?? '').toString(),
    suspendReason: (map['suspendReason'] ?? '').toString(),
    createdAt: (map['createdAt'] ?? '').toString(),
  );

  factory UserAccount.fromJson(Map<String, dynamic> json) =>
      UserAccount.fromMap(json);
}
