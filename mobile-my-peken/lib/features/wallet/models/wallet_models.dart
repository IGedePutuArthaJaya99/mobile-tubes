int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class MonthlySale {
  const MonthlySale({required this.bulan, required this.totalPenjualan});

  final String bulan;
  final int totalPenjualan;

  Map<String, dynamic> toMap() => {
    'bulan': bulan,
    'totalPenjualan': totalPenjualan,
  };

  Map<String, dynamic> toJson() => toMap();

  factory MonthlySale.fromMap(Map<String, dynamic> map) => MonthlySale(
    bulan: (map['bulan'] ?? '').toString(),
    totalPenjualan: _parseInt(map['totalPenjualan']),
  );

  factory MonthlySale.fromJson(Map<String, dynamic> json) =>
      MonthlySale.fromMap(json);
}

class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.tanggal,
    required this.keterangan,
    required this.jumlah,
  });

  final int id, jumlah;
  final String tanggal, keterangan;

  ExpenseItem copyWith({String? tanggal, String? keterangan, int? jumlah}) =>
      ExpenseItem(
        id: id,
        tanggal: tanggal ?? this.tanggal,
        keterangan: keterangan ?? this.keterangan,
        jumlah: jumlah ?? this.jumlah,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'tanggal': tanggal,
    'keterangan': keterangan,
    'jumlah': jumlah,
  };

  Map<String, dynamic> toJson() => toMap();

  factory ExpenseItem.fromMap(Map<String, dynamic> map) => ExpenseItem(
    id: _parseInt(map['id']),
    tanggal: (map['tanggal'] ?? '').toString(),
    keterangan: (map['keterangan'] ?? '').toString(),
    jumlah: _parseInt(map['jumlah']),
  );

  factory ExpenseItem.fromJson(Map<String, dynamic> json) =>
      ExpenseItem.fromMap(json);
}

class WithdrawRecord {
  const WithdrawRecord({
    required this.id,
    required this.tanggal,
    required this.jumlah,
    required this.nomorRekening,
    required this.namaBank,
    required this.status,
    this.alasan,
    this.role = '',
  });

  final int id, jumlah;
  final String tanggal, nomorRekening, namaBank, status, role;
  final String? alasan;

  WithdrawRecord copyWith({
    String? tanggal,
    int? jumlah,
    String? nomorRekening,
    String? namaBank,
    String? status,
    String? alasan,
    String? role,
  }) => WithdrawRecord(
    id: id,
    tanggal: tanggal ?? this.tanggal,
    jumlah: jumlah ?? this.jumlah,
    nomorRekening: nomorRekening ?? this.nomorRekening,
    namaBank: namaBank ?? this.namaBank,
    status: status ?? this.status,
    alasan: alasan ?? this.alasan,
    role: role ?? this.role,
  );

  Map<String, dynamic> toMap({required String role}) => {
    'id': id,
    'role': role,
    'tanggal': tanggal,
    'jumlah': jumlah,
    'nomorRekening': nomorRekening,
    'namaBank': namaBank,
    'status': status,
    'alasan': alasan ?? '',
  };

  Map<String, dynamic> toJson({String? role}) => toMap(role: role ?? this.role);

  factory WithdrawRecord.fromMap(Map<String, dynamic> map) {
    final reason = (map['alasan'] ?? '').toString();
    return WithdrawRecord(
      id: _parseInt(map['id']),
      tanggal: (map['tanggal'] ?? '').toString(),
      jumlah: _parseInt(map['jumlah']),
      nomorRekening: (map['nomorRekening'] ?? '').toString(),
      namaBank: (map['namaBank'] ?? '').toString(),
      status: (map['status'] ?? 'pending').toString(),
      alasan: reason.isNotEmpty ? reason : null,
      role: (map['role'] ?? '').toString(),
    );
  }

  factory WithdrawRecord.fromJson(Map<String, dynamic> json) =>
      WithdrawRecord.fromMap(json);
}
