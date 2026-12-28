double? _parseNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim());
}

class UserAddress {
  const UserAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    this.note = '',
    this.latitude,
    this.longitude,
    this.isPrimary = false,
    this.createdAt = '',
  });

  final String id;
  final String userId;
  final String label;
  final String recipientName;
  final String phone;
  final String fullAddress;
  final String note;
  final double? latitude;
  final double? longitude;
  final bool isPrimary;
  final String createdAt;

  bool get hasPinpoint => latitude != null && longitude != null;

  String get formattedAddress {
    final trimmedNote = note.trim();
    return trimmedNote.isEmpty ? fullAddress : '$fullAddress ($trimmedNote)';
  }

  String get shortLabel => '$label - $recipientName';

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return label.toLowerCase().contains(q) ||
        recipientName.toLowerCase().contains(q) ||
        phone.toLowerCase().contains(q) ||
        fullAddress.toLowerCase().contains(q) ||
        note.toLowerCase().contains(q);
  }

  UserAddress copyWith({
    String? id,
    String? userId,
    String? label,
    String? recipientName,
    String? phone,
    String? fullAddress,
    String? note,
    double? latitude,
    double? longitude,
    bool clearPinpoint = false,
    bool? isPrimary,
    String? createdAt,
  }) => UserAddress(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    label: label ?? this.label,
    recipientName: recipientName ?? this.recipientName,
    phone: phone ?? this.phone,
    fullAddress: fullAddress ?? this.fullAddress,
    note: note ?? this.note,
    latitude: clearPinpoint ? null : (latitude ?? this.latitude),
    longitude: clearPinpoint ? null : (longitude ?? this.longitude),
    isPrimary: isPrimary ?? this.isPrimary,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'label': label,
    'recipientName': recipientName,
    'phone': phone,
    'fullAddress': fullAddress,
    'note': note,
    'latitude': latitude,
    'longitude': longitude,
    'isPrimary': isPrimary,
    'createdAt': createdAt,
  };

  factory UserAddress.fromMap(Map<String, dynamic> map, {String id = ''}) => UserAddress(
    id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
    userId: (map['userId'] ?? '').toString(),
    label: (map['label'] ?? '').toString(),
    recipientName: (map['recipientName'] ?? '').toString(),
    phone: (map['phone'] ?? '').toString(),
    fullAddress: (map['fullAddress'] ?? '').toString(),
    note: (map['note'] ?? '').toString(),
    latitude: _parseNullableDouble(map['latitude']),
    longitude: _parseNullableDouble(map['longitude']),
    isPrimary: map['isPrimary'] == true,
    createdAt: (map['createdAt'] ?? '').toString(),
  );
}
