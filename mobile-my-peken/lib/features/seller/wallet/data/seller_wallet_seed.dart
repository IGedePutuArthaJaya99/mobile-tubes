import '../../../wallet/models/wallet_models.dart';

const kDefaultSellerName = 'Toko Pak Budi';
const kDefaultSellerBank = 'Bank BCA';
const kDefaultSellerAccount = '1234-5678-9012';
const kSellerMinWithdraw = 50000;
const kSellerMaxWithdraw = 30000000;

const kSeedMonthlySales = [
  MonthlySale(bulan: '2026-06', totalPenjualan: 22300000),
  MonthlySale(bulan: '2026-07', totalPenjualan: 19600000),
  MonthlySale(bulan: '2026-08', totalPenjualan: 16400000),
  MonthlySale(bulan: '2026-09', totalPenjualan: 21000000),
  MonthlySale(bulan: '2026-10', totalPenjualan: 24500000),
  MonthlySale(bulan: '2026-11', totalPenjualan: 8200000),
];

const kSeedExpenses = [
  ExpenseItem(id: 1, tanggal: '2026-10-05', keterangan: 'Biaya packaging', jumlah: 500000),
  ExpenseItem(id: 2, tanggal: '2026-10-12', keterangan: 'Ongkos kirim retur', jumlah: 150000),
  ExpenseItem(id: 3, tanggal: '2026-10-20', keterangan: 'Biaya iklan', jumlah: 1000000),
  ExpenseItem(id: 4, tanggal: '2026-11-02', keterangan: 'Biaya packaging', jumlah: 300000),
  ExpenseItem(id: 5, tanggal: '2026-11-07', keterangan: 'Bayar listrik toko', jumlah: 450000),
  ExpenseItem(id: 6, tanggal: '2026-09-10', keterangan: 'Biaya iklan', jumlah: 800000),
];

const kSeedSellerWithdrawals = [
  WithdrawRecord(
    id: 1,
    tanggal: '2026-10-01 09:30',
    jumlah: 2000000,
    nomorRekening: kDefaultSellerAccount,
    namaBank: kDefaultSellerBank,
    status: 'approve',
  ),
  WithdrawRecord(
    id: 2,
    tanggal: '2026-10-15 14:00',
    jumlah: 5000000,
    nomorRekening: kDefaultSellerAccount,
    namaBank: kDefaultSellerBank,
    status: 'pending',
    alasan: 'Sedang dalam proses verifikasi admin',
  ),
  WithdrawRecord(
    id: 3,
    tanggal: '2026-09-20 11:15',
    jumlah: 1500000,
    nomorRekening: kDefaultSellerAccount,
    namaBank: kDefaultSellerBank,
    status: 'reject',
    alasan: 'Data rekening tidak sesuai dengan data pendaftaran',
  ),
];
