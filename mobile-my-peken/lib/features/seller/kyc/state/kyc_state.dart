import 'package:flutter/foundation.dart';
import '../../wallet/data/seller_wallet_seed.dart';
import '../models/kyc_submission.dart';

class KycState extends ChangeNotifier {
  KycSubmission? submission;

  String get storeName =>
      submission?.namaToko.isNotEmpty == true ? submission!.namaToko : kDefaultSellerName;
  String get bankName =>
      submission?.bank.isNotEmpty == true ? submission!.bank : kDefaultSellerBank;
  String get accountNumber => submission?.nomorRekening.isNotEmpty == true
      ? submission!.nomorRekening
      : kDefaultSellerAccount;

  void submit(KycSubmission data) {
    submission = data.copyWith(status: KycStatus.pending);
    notifyListeners();
  }

  void approveSimulation() {
    if (submission == null) return;
    submission = submission!.copyWith(status: KycStatus.approved);
    notifyListeners();
  }

  void reopenForm() {
    if (submission == null) return;
    submission = submission!.copyWith(status: KycStatus.draft);
    notifyListeners();
  }

  void reset() {
    submission = null;
    notifyListeners();
  }
}
