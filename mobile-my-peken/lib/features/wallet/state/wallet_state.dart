import 'package:flutter/foundation.dart';
import '../../../core/utils/formatters.dart';
import '../../buyer/wallet/data/buyer_wallet_seed.dart';
import '../../buyer/wallet/models/refund_item.dart';
import '../../seller/wallet/data/seller_wallet_seed.dart';
import '../models/wallet_models.dart';

class WalletState extends ChangeNotifier {
  final List<RefundItem> refunds = List.of(kSeedRefunds);
  final List<WithdrawRecord> buyerWithdrawals = List.of(kSeedBuyerWithdrawals);

  final List<MonthlySale> monthlySales = List.of(kSeedMonthlySales);
  final List<ExpenseItem> expenses = List.of(kSeedExpenses);
  final List<WithdrawRecord> sellerWithdrawals = List.of(kSeedSellerWithdrawals);

  int get totalRefund => refunds.fold(0, (s, r) => s + r.jumlah);
  int get totalBuyerWithdrawn => buyerWithdrawals
      .where((w) => w.status == 'berhasil')
      .fold(0, (s, w) => s + w.jumlah);
  int get buyerBalance => totalRefund - totalBuyerWithdrawn;

  int get totalGrossSales => monthlySales.fold(0, (s, m) => s + m.totalPenjualan);
  int get totalExpenses => expenses.fold(0, (s, e) => s + e.jumlah);
  int get totalSellerWithdrawn => sellerWithdrawals
      .where((w) => w.status == 'approve')
      .fold(0, (s, w) => s + w.jumlah);
  int get sellerBalance => totalGrossSales - totalExpenses - totalSellerWithdrawn;

  String? withdrawBuyer({
    required int amount,
    required String bankName,
    required String accountNumber,
  }) {
    if (amount < kBuyerMinWithdraw) {
      return 'Minimum penarikan adalah ${formatRupiah(kBuyerMinWithdraw)}.';
    }
    if (amount > buyerBalance) {
      return 'Jumlah penarikan melebihi saldo kamu.';
    }
    if (onlyDigits(accountNumber).length < 8) {
      buyerWithdrawals.insert(
        0,
        WithdrawRecord(
          id: DateTime.now().millisecondsSinceEpoch,
          tanggal: formatNowStamp(),
          jumlah: amount,
          nomorRekening: accountNumber,
          namaBank: bankName,
          status: 'gagal',
          alasan: 'Nomor rekening tidak valid (minimal 8 digit angka)',
        ),
      );
      notifyListeners();
      return 'Penarikan gagal: nomor rekening minimal 8 digit. Tercatat di riwayat.';
    }
    buyerWithdrawals.insert(
      0,
      WithdrawRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        tanggal: formatNowStamp(),
        jumlah: amount,
        nomorRekening: accountNumber,
        namaBank: bankName,
        status: 'berhasil',
      ),
    );
    notifyListeners();
    return null;
  }

  void addExpense({
    required String date,
    required String note,
    required int amount,
  }) {
    expenses.add(
      ExpenseItem(
        id: DateTime.now().millisecondsSinceEpoch,
        tanggal: date,
        keterangan: note,
        jumlah: amount,
      ),
    );
    notifyListeners();
  }

  String? withdrawSeller({
    required int amount,
    required String bankName,
    required String accountNumber,
  }) {
    if (amount < kSellerMinWithdraw) {
      return 'Minimum penarikan adalah ${formatRupiah(kSellerMinWithdraw)}.';
    }
    if (amount > sellerBalance) {
      return 'Jumlah penarikan melebihi saldo toko.';
    }
    if (amount > kSellerMaxWithdraw) {
      return 'Maksimum penarikan per transaksi ${formatRupiah(kSellerMaxWithdraw)}.';
    }
    sellerWithdrawals.insert(
      0,
      WithdrawRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        tanggal: formatNowStamp(),
        jumlah: amount,
        nomorRekening: accountNumber,
        namaBank: bankName,
        status: 'approve',
      ),
    );
    notifyListeners();
    return null;
  }
}
