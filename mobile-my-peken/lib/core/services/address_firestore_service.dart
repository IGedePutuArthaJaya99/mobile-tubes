import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/buyer/address/models/user_address.dart';

class AddressFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('addresses');

  static List<UserAddress> sortAddresses(List<UserAddress> list) {
    final sorted = List<UserAddress>.of(list);
    sorted.sort((a, b) {
      if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  Stream<List<UserAddress>> watchAddresses(String userId) {
    if (!isReady || userId.isEmpty) return const Stream.empty();
    return _col.where('userId', isEqualTo: userId).snapshots().map((snap) {
      final list = snap.docs
          .map((doc) => UserAddress.fromMap(doc.data(), id: doc.id))
          .toList();
      return sortAddresses(list);
    });
  }

  Future<({String? id, String? error})> createAddress(UserAddress address) async {
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      if (address.isPrimary) {
        final existing = await _col.where('userId', isEqualTo: address.userId).get();
        for (final doc in existing.docs) {
          if (doc.data()['isPrimary'] == true) {
            batch.update(doc.reference, {'isPrimary': false});
          }
        }
      }
      final newDoc = _col.doc();
      batch.set(newDoc, address.toMap());
      await batch.commit();
      return (id: newDoc.id, error: null);
    } catch (_) {
      return (
        id: null,
        error: 'Gagal menyimpan alamat. Periksa koneksi internet kamu.',
      );
    }
  }

  Future<String?> updateAddress(UserAddress address) async {
    try {
      if (!address.isPrimary) {
        await _col.doc(address.id).update(address.toMap());
        return null;
      }
      final batch = FirebaseFirestore.instance.batch();
      final existing = await _col.where('userId', isEqualTo: address.userId).get();
      for (final doc in existing.docs) {
        if (doc.id != address.id && doc.data()['isPrimary'] == true) {
          batch.update(doc.reference, {'isPrimary': false});
        }
      }
      batch.update(_col.doc(address.id), address.toMap());
      await batch.commit();
      return null;
    } catch (_) {
      return 'Gagal memperbarui alamat. Periksa koneksi internet kamu.';
    }
  }

  Future<String?> setPrimaryAddress({
    required String userId,
    required String addressId,
  }) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final existing = await _col.where('userId', isEqualTo: userId).get();
      for (final doc in existing.docs) {
        final shouldBePrimary = doc.id == addressId;
        if ((doc.data()['isPrimary'] == true) != shouldBePrimary) {
          batch.update(doc.reference, {'isPrimary': shouldBePrimary});
        }
      }
      await batch.commit();
      return null;
    } catch (_) {
      return 'Gagal mengubah alamat utama. Periksa koneksi internet kamu.';
    }
  }

  Future<String?> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final existing = await _col.where('userId', isEqualTo: userId).get();
      var deletedWasPrimary = false;
      final remaining = <UserAddress>[];

      for (final doc in existing.docs) {
        final item = UserAddress.fromMap(doc.data(), id: doc.id);
        if (doc.id == addressId) {
          deletedWasPrimary = item.isPrimary;
          batch.delete(doc.reference);
        } else {
          remaining.add(item);
        }
      }

      if (deletedWasPrimary && remaining.isNotEmpty) {
        final nextPrimary = sortAddresses(remaining).first;
        batch.update(_col.doc(nextPrimary.id), {'isPrimary': true});
      }

      await batch.commit();
      return null;
    } catch (_) {
      return 'Gagal menghapus alamat. Periksa koneksi internet kamu.';
    }
  }
}
