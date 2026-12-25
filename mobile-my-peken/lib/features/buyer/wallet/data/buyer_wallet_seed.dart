import '../../../wallet/models/wallet_models.dart';
import '../models/refund_item.dart';

const kBuyerMinWithdraw = 10000;

const kSeedRefunds = [
  RefundItem(
    id: 1,
    tanggal: '2026-10-10',
    namaProduk: 'Kopi Arabika Kintamani 250g',
    jumlah: 990000,
    alasan: 'Produk rusak saat diterima',
  ),
  RefundItem(
    id: 2,
    tanggal: '2026-10-22',
    namaProduk: 'Beras Merah Organik Jatiluwih 1kg',
    jumlah: 99000,
    alasan: 'Produk tidak sesuai deskripsi',
  ),
  RefundItem(
    id: 3,
    tanggal: '2026-11-01',
    namaProduk: 'Lulur Tradisional Boreh Bali',
    jumlah: 99000,
    alasan: 'Paket tidak terkirim',
  ),
];

const kSeedBuyerWithdrawals = [
  WithdrawRecord(
    id: 1,
    tanggal: '2026-10-25 10:00',
    jumlah: 500000,
    nomorRekening: '9876-5432-1098',
    namaBank: 'Bank Mandiri',
    status: 'berhasil',
  ),
  WithdrawRecord(
    id: 2,
    tanggal: '2026-11-03 15:30',
    jumlah: 300000,
    nomorRekening: '123',
    namaBank: 'Bank Mandiri',
    status: 'gagal',
    alasan: 'Nomor rekening tujuan tidak valid',
  ),
];
