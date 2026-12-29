double _parseDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

class AddressModel {
  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    this.note = '',
    this.latitude = 0,
    this.longitude = 0,
    this.isPrimary = false,
    this.createdAt = '',
  });

  final String id, userId, label, recipientName, phone, fullAddress, note;
  final double latitude, longitude;
  final bool isPrimary;
  final String createdAt;

  AddressModel copyWith({
    String? userId,
    String? label,
    String? recipientName,
    String? phone,
    String? fullAddress,
    String? note,
    double? latitude,
    double? longitude,
    bool? isPrimary,
    String? createdAt,
  }) => AddressModel(
    id: id,
    userId: userId ?? this.userId,
    label: label ?? this.label,
    recipientName: recipientName ?? this.recipientName,
    phone: phone ?? this.phone,
    fullAddress: fullAddress ?? this.fullAddress,
    note: note ?? this.note,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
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

  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory AddressModel.fromMap(Map<String, dynamic> map, {String id = ''}) =>
      AddressModel(
        id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
        userId: (map['userId'] ?? '').toString(),
        label: (map['label'] ?? '').toString(),
        recipientName: (map['recipientName'] ?? '').toString(),
        phone: (map['phone'] ?? '').toString(),
        fullAddress: (map['fullAddress'] ?? '').toString(),
        note: (map['note'] ?? '').toString(),
        latitude: _parseDouble(map['latitude']),
        longitude: _parseDouble(map['longitude']),
        isPrimary: map['isPrimary'] == true || map['isPrimary'] == 'true',
        createdAt: (map['createdAt'] ?? '').toString(),
      );

  factory AddressModel.fromJson(Map<String, dynamic> json) =>
      AddressModel.fromMap(json);
}
