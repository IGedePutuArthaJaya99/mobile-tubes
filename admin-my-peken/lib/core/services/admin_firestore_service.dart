import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/kyc_approval/models/kyc_request.dart';
import '../../features/master_data/models/managed_store.dart';
import '../../features/master_data/models/managed_user.dart';

class AdminFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<List<KycRequest>> watchKycList() => _db.collection('kyc_submissions').snapshots().map(
    (snap) {
      final list = snap.docs.map((d) => KycRequest.fromMap(d.data(), id: d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    },
  );

  Stream<List<ManagedUser>> watchUsers() => _db.collection('users').snapshots().map(
    (snap) {
      final list = snap.docs.map((d) => ManagedUser.fromMap(d.data(), id: d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    },
  );

  Stream<List<ManagedStore>> watchStores() => _db.collection('stores').snapshots().map(
    (snap) {
      final list = snap.docs.map((d) => ManagedStore.fromMap(d.data(), id: d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    },
  );

  Future<void> approveKyc(KycRequest req) async {
    final kycRef = _db.collection('kyc_submissions').doc(req.id);
    final kycDoc = await kycRef.get();
    if (!kycDoc.exists) {
      throw StateError('Data pengajuan KYC sudah tidak ditemukan.');
    }
    final currentStatus = (kycDoc.data()?['status'] ?? '').toString();
    if (currentStatus != KycStatus.pending.name) {
      throw StateError('Pengajuan KYC ini sudah diproses sebelumnya.');
    }

    final batch = _db.batch();
    batch.update(kycRef, {
      'status': KycStatus.approved.name,
      'rejectionReason': '',
    });

    if (req.userId.isNotEmpty) {
      final userRef = _db.collection('users').doc(req.userId);
      final userDoc = await userRef.get();
      if (!userDoc.exists) {
        throw StateError('Akun pemilik sudah tidak ditemukan.');
      }
      batch.update(userRef, {'isSeller': true});
    }

    final storeId = req.userId.isNotEmpty ? req.userId : req.id;
    final store = ManagedStore(
      id: storeId,
      ownerId: req.userId,
      ownerUsername: req.ownerUsername,
      namaToko: req.namaToko,
      nomorTelepon: req.nomorTelepon,
      kabupaten: req.kabupaten,
      alamatLengkap: req.alamatLengkap,
      logoBase64: req.logoBase64,
      status: 'active',
      createdAt: req.createdAt,
    );
    batch.set(_db.collection('stores').doc(storeId), store.toMap());
    await batch.commit();
  }

  Future<void> rejectKyc(String kycId, String reason) =>
      _db.collection('kyc_submissions').doc(kycId).update({
        'status': KycStatus.rejected.name,
        'rejectionReason': reason.trim(),
      });

// SuspendUser, ActivateUser, SuspwndStore, ActivateStore
  Future<void> updateModeration({
    required String collection,
    required String docId,
    required String status,
    String type = '',
    String until = '',
    String reason = '',
  }) => _db.collection(collection).doc(docId).update({
    'status': status,
    'suspendType': type,
    'suspendUntil': until,
    'suspendReason': reason.trim(),
  });

  Future<void> deleteUser(String userId) async {
    final storesSnap = await _db.collection('stores').where('ownerId', isEqualTo: userId).get();
    final kycSnap = await _db.collection('kyc_submissions').where('userId', isEqualTo: userId).get();
    final batch = _db.batch();
    batch.delete(_db.collection('users').doc(userId));
    batch.delete(_db.collection('stores').doc(userId));
    batch.delete(_db.collection('kyc_submissions').doc(userId));
    batch.delete(_db.collection('carts').doc(userId));
    for (final doc in storesSnap.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in kycSnap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> deleteStore(ManagedStore store) async {
    final batch = _db.batch();
    batch.delete(_db.collection('stores').doc(store.id));
    batch.delete(_db.collection('kyc_submissions').doc(store.id));
    if (store.ownerId.isNotEmpty) {
      batch.delete(_db.collection('kyc_submissions').doc(store.ownerId));
      final kycSnap = await _db
          .collection('kyc_submissions')
          .where('userId', isEqualTo: store.ownerId)
          .get();
      for (final doc in kycSnap.docs) {
        batch.delete(doc.reference);
      }
      final userRef = _db.collection('users').doc(store.ownerId);
      final userDoc = await userRef.get();
      if (userDoc.exists) {
        batch.update(userRef, {'isSeller': false});
      }
    }
    await batch.commit();
  }
}
