class MonthlySale {
  const MonthlySale({required this.bulan, required this.totalPenjualan});

  final String bulan;
  final int totalPenjualan;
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

  Map<String, dynamic> toMap() => {
    'id': id,
    'tanggal': tanggal,
    'keterangan': keterangan,
    'jumlah': jumlah,
  };

  factory ExpenseItem.fromMap(Map<String, dynamic> map) => ExpenseItem(
    id: (map['id'] as num?)?.toInt() ?? 0,
    tanggal: (map['tanggal'] ?? '').toString(),
    keterangan: (map['keterangan'] ?? '').toString(),
    jumlah: (map['jumlah'] as num?)?.toInt() ?? 0,
  );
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
  });

  final int id, jumlah;
  final String tanggal, nomorRekening, namaBank, status;
  final String? alasan;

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

  factory WithdrawRecord.fromMap(Map<String, dynamic> map) {
    final reason = (map['alasan'] ?? '').toString();
    return WithdrawRecord(
      id: (map['id'] as num?)?.toInt() ?? 0,
      tanggal: (map['tanggal'] ?? '').toString(),
      jumlah: (map['jumlah'] as num?)?.toInt() ?? 0,
      nomorRekening: (map['nomorRekening'] ?? '').toString(),
      namaBank: (map['namaBank'] ?? '').toString(),
      status: (map['status'] ?? 'pending').toString(),
      alasan: reason.isNotEmpty ? reason : null,
    );
  }
}
