import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/wallet_firestore_service.dart';
import '../../../core/utils/formatters.dart';
import '../../buyer/wallet/data/buyer_wallet_seed.dart';
import '../../buyer/wallet/models/refund_item.dart';
import '../../seller/wallet/data/seller_wallet_seed.dart';
import '../models/wallet_models.dart';

class WalletState extends ChangeNotifier {
  WalletState() {
    if (_service.isReady) _startRealtime();
  }

  final _service = WalletFirestoreService();
  final List<RefundItem> refunds = List.of(kSeedRefunds);
  final List<WithdrawRecord> buyerWithdrawals = List.of(kSeedBuyerWithdrawals);

  final List<MonthlySale> monthlySales = List.of(kSeedMonthlySales);
  final List<ExpenseItem> expenses = List.of(kSeedExpenses);
  final List<WithdrawRecord> sellerWithdrawals = List.of(kSeedSellerWithdrawals);

  StreamSubscription<List<WithdrawRecord>>? _buyerWSub;
  StreamSubscription<List<WithdrawRecord>>? _sellerWSub;
  StreamSubscription<List<ExpenseItem>>? _expSub;

  void _startRealtime() {
    _buyerWSub = _service.watchWithdrawals('buyer').listen((remote) {
      if (remote.isEmpty) return;
      buyerWithdrawals
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
    _sellerWSub = _service.watchWithdrawals('seller').listen((remote) {
      if (remote.isEmpty) return;
      sellerWithdrawals
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
    _expSub = _service.watchExpenses().listen((remote) {
      if (remote.isEmpty) return;
      expenses
        ..clear()
        ..addAll(remote);
      notifyListeners();
    });
  }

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
      final failed = WithdrawRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        tanggal: formatNowStamp(),
        jumlah: amount,
        nomorRekening: accountNumber,
        namaBank: bankName,
        status: 'gagal',
        alasan: 'Nomor rekening tidak valid (minimal 8 digit angka)',
      );
      buyerWithdrawals.insert(0, failed);
      notifyListeners();
      if (_service.isReady) _service.addWithdrawal(failed, role: 'buyer');
      return 'Penarikan gagal: nomor rekening minimal 8 digit. Tercatat di riwayat.';
    }
    final record = WithdrawRecord(
      id: DateTime.now().millisecondsSinceEpoch,
      tanggal: formatNowStamp(),
      jumlah: amount,
      nomorRekening: accountNumber,
      namaBank: bankName,
      status: 'berhasil',
    );
    buyerWithdrawals.insert(0, record);
    notifyListeners();
    if (_service.isReady) _service.addWithdrawal(record, role: 'buyer');
    return null;
  }

  void addExpense({
    required String date,
    required String note,
    required int amount,
  }) {
    final item = ExpenseItem(
      id: DateTime.now().millisecondsSinceEpoch,
      tanggal: date,
      keterangan: note,
      jumlah: amount,
    );
    expenses.add(item);
    notifyListeners();
    if (_service.isReady) _service.addExpense(item);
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
    final record = WithdrawRecord(
      id: DateTime.now().millisecondsSinceEpoch,
      tanggal: formatNowStamp(),
      jumlah: amount,
      nomorRekening: accountNumber,
      namaBank: bankName,
      status: 'approve',
    );
    sellerWithdrawals.insert(0, record);
    notifyListeners();
    if (_service.isReady) _service.addWithdrawal(record, role: 'seller');
    return null;
  }

  @override
  void dispose() {
    _buyerWSub?.cancel();
    _sellerWSub?.cancel();
    _expSub?.cancel();
    super.dispose();
  }
}
