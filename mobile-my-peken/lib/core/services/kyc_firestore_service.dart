import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/seller/kyc/models/kyc_submission.dart';

const int kMaxFirestorePhotoChars = 900000; //900kb

class KycFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('kyc_submissions');

  Future<String?> submitKyc(KycSubmission data) async {
    if (data.userId.isEmpty) return 'Sesi akun tidak valid. Silakan masuk ulang.';
    final payload = data.copyWith(status: KycStatus.pending, rejectionReason: '').toMap();
    final totalChars = (payload['logoBase64'] as String).length +
        (payload['ktpBase64'] as String).length +
        (payload['selfieBase64'] as String).length;
    if (totalChars > kMaxFirestorePhotoChars) {
      return 'Ukuran total 3 foto terlalu besar. Gunakan foto yang lebih kecil.';
    }
    try {
      final storeDoc = await FirebaseFirestore.instance.collection('stores').doc(data.userId).get();
      if (storeDoc.exists) {
        return 'Akun ini sudah memiliki toko terdaftar.';
      }
      final existing = await _col.doc(data.userId).get();
      if (existing.exists) {
        final status = (existing.data()?['status'] ?? '').toString();
        if (status == KycStatus.approved.name) {
          return 'Pengajuan toko akun ini sudah disetujui Admin.';
        }
        if (status == KycStatus.pending.name) {
          return 'Pengajuan toko kamu masih menunggu verifikasi Admin.';
        }
      }
      await _col.doc(data.userId).set(payload);
      return null;
    } catch (_) {
      return 'Gagal mengirim pengajuan KYC. Periksa koneksi internet kamu.';
    }
  }

  Stream<KycSubmission?> watchKyc(String userId) => _col.doc(userId).snapshots().map(
    (doc) => doc.exists && doc.data() != null
        ? KycSubmission.fromMap(doc.data()!, id: doc.id)
        : null,
  );
}
