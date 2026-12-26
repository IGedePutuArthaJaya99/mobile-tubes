import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/auth/models/user_account.dart';
import '../utils/formatters.dart';

class AuthFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  CollectionReference<Map<String, dynamic>> get _stores =>
      FirebaseFirestore.instance.collection('stores');

  Future<String?> register({
    required String username,
    required String phone,
    required String password,
  }) async {
    final cleanUser = username.trim();
    final lowerUser = cleanUser.toLowerCase();
    final cleanPhone = phone.trim();
    try {
      final byUser = await _users.where('usernameLower', isEqualTo: lowerUser).limit(1).get();
      if (byUser.docs.isNotEmpty) {
        return 'Username sudah terdaftar. Gunakan username lain.';
      }
      final byPhone = await _users.where('phone', isEqualTo: cleanPhone).limit(1).get();
      if (byPhone.docs.isNotEmpty) {
        return 'Nomor telepon sudah terdaftar.';
      }
      final doc = _users.doc();
      final account = UserAccount(
        id: doc.id,
        username: cleanUser,
        phone: cleanPhone,
        password: password,
        isSeller: false,
        status: 'active',
        createdAt: formatTodayDate(),
      );
      await doc.set({...account.toMap(), 'usernameLower': lowerUser});
      return null;
    } catch (_) {
      return 'Gagal terhubung ke server. Periksa koneksi internet kamu.';
    }
  }

  Future<({UserAccount? user, String? error})> login({
    required String username,
    required String password,
  }) async {
    final lowerUser = username.trim().toLowerCase();
    try {
      final snap = await _users.where('usernameLower', isEqualTo: lowerUser).limit(1).get();
      if (snap.docs.isEmpty) {
        return (user: null, error: 'Username belum terdaftar. Silakan daftar terlebih dahulu.');
      }
      final doc = snap.docs.first;
      final account = UserAccount.fromMap(doc.data(), id: doc.id);
      if (account.password != password) {
        return (user: null, error: 'Username atau password salah.');
      }
      if (account.isSuspended) {
        final reason = account.suspendReason.isNotEmpty
            ? account.suspendReason
            : 'Hubungi Admin MyPeken.';
        final dur = account.suspendUntil.isNotEmpty ? ' (${account.suspendUntil})' : '';
        return (user: null, error: 'Akun disuspend$dur: $reason');
      }
      return (user: account, error: null);
    } catch (_) {
      return (user: null, error: 'Gagal masuk ke server. Periksa koneksi internet kamu.');
    }
  }

  Future<Map<String, dynamic>?> getStore(String ownerId) async {
    try {
      final doc = await _stores.doc(ownerId).get();
      return doc.exists ? doc.data() : null;
    } catch (_) {
      return null;
    }
  }

  Stream<UserAccount?> watchUser(String uid) => _users.doc(uid).snapshots().map(
    (doc) => doc.exists && doc.data() != null ? UserAccount.fromMap(doc.data()!, id: doc.id) : null,
  );

  Stream<Map<String, dynamic>?> watchStore(String ownerId) =>
      _stores.doc(ownerId).snapshots().map((doc) => doc.exists ? doc.data() : null);
}
