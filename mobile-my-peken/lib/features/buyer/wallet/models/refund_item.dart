int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class RefundItem {
  const RefundItem({
    required this.id,
    required this.tanggal,
    required this.namaProduk,
    required this.jumlah,
    required this.alasan,
  });

  final int id, jumlah;
  final String tanggal, namaProduk, alasan;

  RefundItem copyWith({
    String? tanggal,
    String? namaProduk,
    int? jumlah,
    String? alasan,
  }) => RefundItem(
    id: id,
    tanggal: tanggal ?? this.tanggal,
    namaProduk: namaProduk ?? this.namaProduk,
    jumlah: jumlah ?? this.jumlah,
    alasan: alasan ?? this.alasan,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'tanggal': tanggal,
    'namaProduk': namaProduk,
    'jumlah': jumlah,
    'alasan': alasan,
  };

  Map<String, dynamic> toJson() => toMap();

  factory RefundItem.fromMap(Map<String, dynamic> map) => RefundItem(
    id: _parseInt(map['id']),
    tanggal: (map['tanggal'] ?? '').toString(),
    namaProduk: (map['namaProduk'] ?? '').toString(),
    jumlah: _parseInt(map['jumlah']),
    alasan: (map['alasan'] ?? '').toString(),
  );

  factory RefundItem.fromJson(Map<String, dynamic> json) =>
      RefundItem.fromMap(json);
}
