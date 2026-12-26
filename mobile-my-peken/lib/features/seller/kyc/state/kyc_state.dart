import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/services/kyc_firestore_service.dart';
import '../../wallet/data/seller_wallet_seed.dart';
import '../models/kyc_submission.dart';

class KycState extends ChangeNotifier {
  final _service = KycFirestoreService();
  StreamSubscription<KycSubmission?>? _sub;

  KycSubmission? submission;
  bool _editingDraft = false;

  String get storeName =>
      submission?.namaToko.isNotEmpty == true ? submission!.namaToko : kDefaultSellerName;
  String get bankName =>
      submission?.bank.isNotEmpty == true ? submission!.bank : kDefaultSellerBank;
  String get accountNumber => submission?.nomorRekening.isNotEmpty == true
      ? submission!.nomorRekening
      : kDefaultSellerAccount;

  void bindUser(String userId) {
    _sub?.cancel();
    _sub = null;
    _editingDraft = false;
    if (userId.isEmpty || !_service.isReady) return;
    _sub = _service.watchKyc(userId).listen(
      (data) {
        if (_editingDraft) return;
        submission = data;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void setSubmission(KycSubmission? data) {
    submission = data;
    notifyListeners();
  }

  void submit(KycSubmission data) {
    if (submission?.isApproved == true || submission?.status == KycStatus.pending) return;
    _editingDraft = false;
    submission = data.copyWith(status: KycStatus.pending, rejectionReason: '');
    notifyListeners();
  }

  Future<String?> submitAsync(KycSubmission data) async {
    if (submission?.isApproved == true) {
      return 'Toko kamu sudah terdaftar dan disetujui Admin.';
    }
    if (submission?.status == KycStatus.pending) {
      return 'Pengajuan toko kamu masih menunggu verifikasi Admin.';
    }
    _editingDraft = false;
    if (_service.isReady) {
      final err = await _service.submitKyc(data);
      if (err != null) return err;
    }
    submission = data.copyWith(status: KycStatus.pending, rejectionReason: '');
    notifyListeners();
    return null;
  }

  void approveSimulation() {
    if (submission == null) return;
    submission = submission!.copyWith(status: KycStatus.approved, rejectionReason: '');
    notifyListeners();
  }

  void rejectSimulation(String reason) {
    if (submission == null) return;
    submission = submission!.copyWith(status: KycStatus.rejected, rejectionReason: reason.trim());
    notifyListeners();
  }

  void reopenForm() {
    if (submission == null || !submission!.isRejected) return;
    _editingDraft = true;
    submission = submission!.copyWith(status: KycStatus.draft);
    notifyListeners();
  }

  void reset() {
    _sub?.cancel();
    _sub = null;
    _editingDraft = false;
    submission = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
