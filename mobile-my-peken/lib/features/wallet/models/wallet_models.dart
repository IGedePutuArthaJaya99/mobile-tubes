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
}
