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
}
