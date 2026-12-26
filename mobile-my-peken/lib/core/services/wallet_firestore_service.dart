import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/wallet/models/wallet_models.dart';

class WalletFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<List<WithdrawRecord>> watchWithdrawals(String role) => _db
      .collection('withdrawals')
      .where('role', isEqualTo: role)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map((d) => WithdrawRecord.fromMap(d.data())).toList();
        list.sort((a, b) => b.id.compareTo(a.id));
        return list;
      });

  Future<void> addWithdrawal(WithdrawRecord record, {required String role}) async {
    try {
      await _db.collection('withdrawals').doc('${record.id}').set(record.toMap(role: role));
    } catch (_) {}
  }

  Stream<List<ExpenseItem>> watchExpenses() => _db.collection('expenses').snapshots().map((snap) {
    final list = snap.docs.map((d) => ExpenseItem.fromMap(d.data())).toList();
    list.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    return list;
  });

  Future<void> addExpense(ExpenseItem item) async {
    try {
      await _db.collection('expenses').doc('${item.id}').set(item.toMap());
    } catch (_) {}
  }
}
