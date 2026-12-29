class UserAccount {
  const UserAccount({
    required this.id,
    required this.username,
    required this.phone,
    required this.password,
    this.isSeller = false,
    this.status = 'active',
    this.suspendType = '',
    this.suspendUntil = '',
    this.suspendReason = '',
    this.createdAt = '',
  });

  final String id, username, phone, password;
  final bool isSeller;
  final String status, suspendType, suspendUntil, suspendReason, createdAt;

  String get usernameLower => username.trim().toLowerCase();
  String get roleLabel => isSeller ? 'Pembeli & Penjual' : 'Pembeli';
  bool get isSuspended => status == 'suspended';

  UserAccount copyWith({
    String? username,
    String? phone,
    String? password,
    bool? isSeller,
    String? status,
    String? suspendType,
    String? suspendUntil,
    String? suspendReason,
  }) => UserAccount(
    id: id,
    username: username ?? this.username,
    phone: phone ?? this.phone,
    password: password ?? this.password,
    isSeller: isSeller ?? this.isSeller,
    status: status ?? this.status,
    suspendType: suspendType ?? this.suspendType,
    suspendUntil: suspendUntil ?? this.suspendUntil,
    suspendReason: suspendReason ?? this.suspendReason,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'username': username,
    'phone': phone,
    'password': password,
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
    phone: (map['phone'] ?? '').toString(),
    password: (map['password'] ?? '').toString(),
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
