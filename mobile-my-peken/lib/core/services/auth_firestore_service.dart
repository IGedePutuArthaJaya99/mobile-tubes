import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../features/auth/models/user_account.dart';
import '../utils/auth_errors.dart';
import '../utils/formatters.dart';

typedef GoogleSignInResult = ({String? error, bool cancelled});

class _GoogleAuthInput {
  const _GoogleAuthInput({this.provider, this.credential});

  final GoogleAuthProvider? provider;
  final AuthCredential? credential;

  bool get cancelled => provider == null && credential == null;
}

class AuthFirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;
  bool _googleInitialized = false;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _stores => _db.collection('stores');

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentAuthUser => _auth.currentUser;

  Future<String?> register({
    required String username,
    required String phone,
    required String email,
    required String password,
  }) async {
    if (!isReady) return 'Firebase belum siap. Periksa koneksi internet kamu.';
    final cleanUser = username.trim();
    final lowerUser = cleanUser.toLowerCase();
    final cleanPhone = phone.trim();
    final cleanEmail = email.trim().toLowerCase();
    try {
      final byUser = await _users.where('usernameLower', isEqualTo: lowerUser).limit(1).get();
      if (byUser.docs.isNotEmpty) {
        return 'Username sudah terdaftar. Gunakan username lain.';
      }
      final byPhone = await _users.where('phone', isEqualTo: cleanPhone).limit(1).get();
      if (byPhone.docs.isNotEmpty) {
        return 'Nomor telepon sudah terdaftar.';
      }
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final uid = cred.user!.uid;
      final account = UserAccount(
        id: uid,
        username: cleanUser,
        email: cleanEmail,
        phone: cleanPhone,
        provider: 'password',
        isSeller: false,
        status: 'active',
        createdAt: formatTodayDate(),
      );
      try {
        await _users.doc(uid).set(account.toMap(), SetOptions(merge: true));
      } catch (_) {
        await cred.user?.delete();
        return 'Gagal menyimpan profil akun. Silakan coba lagi.';
      }
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (!isReady) return 'Firebase belum siap. Periksa koneksi internet kamu.';
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return await _checkAccountStatus(cred.user);
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<GoogleSignInResult> signInWithGoogle() async {
    if (!isReady) {
      return (error: 'Firebase belum siap. Periksa koneksi internet kamu.', cancelled: false);
    }
    try {
      final input = await _googleAuthInput();
      if (input.cancelled) return (error: null, cancelled: true);
      final UserCredential cred = input.provider != null
          ? (kIsWeb
              ? await _auth.signInWithPopup(input.provider!)
              : await _auth.signInWithProvider(input.provider!))
          : await _auth.signInWithCredential(input.credential!);
      await ensureProfile(cred.user);
      final statusError = await _checkAccountStatus(cred.user);
      return (error: statusError, cancelled: false);
    } catch (e) {
      return (error: authErrorMessage(e), cancelled: false);
    }
  }

  /// Menautkan Google ke akun yang sedang masuk (mis. akun yang awalnya daftar manual).
  Future<String?> linkGoogle() async {
    if (!isReady) return 'Firebase belum siap. Periksa koneksi internet kamu.';
    final user = _auth.currentUser;
    if (user == null) return 'Silakan masuk terlebih dahulu.';
    try {
      final input = await _googleAuthInput();
      if (input.cancelled) return null;
      if (input.provider != null) {
        await (kIsWeb
            ? user.linkWithPopup(input.provider!)
            : user.linkWithProvider(input.provider!));
      } else {
        await user.linkWithCredential(input.credential!);
      }
      await _users.doc(user.uid).set(
        {'email': user.email ?? '', 'photoUrl': user.photoURL ?? ''},
        SetOptions(merge: true),
      );
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  /// Menambahkan password agar akun Google juga bisa masuk secara manual.
  Future<String?> linkEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!isReady) return 'Firebase belum siap. Periksa koneksi internet kamu.';
    final user = _auth.currentUser;
    if (user == null) return 'Silakan masuk terlebih dahulu.';
    final cleanEmail = email.trim().toLowerCase();
    try {
      final cred = EmailAuthProvider.credential(email: cleanEmail, password: password);
      await user.linkWithCredential(cred);
      await _users.doc(user.uid).set({'email': cleanEmail}, SetOptions(merge: true));
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<void> signOut() async {
    if (!isReady) return;
    try {
      await _auth.signOut();
      if (!kIsWeb && _googleInitialized) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  Future<UserAccount?> getUser(String uid) async {
    if (!isReady || uid.isEmpty) return null;
    final doc = await _users.doc(uid).get();
    return doc.exists && doc.data() != null ? UserAccount.fromMap(doc.data()!, id: doc.id) : null;
  }

  /// Memastikan setiap akun Auth memiliki dokumen profil di `users/{uid}`.
  Future<UserAccount> ensureProfile(User? user) async {
    if (user == null) throw StateError('Akun Firebase Auth tidak valid.');
    final doc = _users.doc(user.uid);
    final snap = await doc.get();
    if (snap.exists && snap.data() != null) {
      return UserAccount.fromMap(snap.data()!, id: snap.id);
    }
    final username = await _suggestUniqueUsername(user.displayName ?? user.email ?? 'user');
    final account = UserAccount(
      id: user.uid,
      username: username,
      email: (user.email ?? '').toLowerCase(),
      photoUrl: user.photoURL ?? '',
      provider: user.providerData.any((p) => p.providerId == 'google.com')
          ? 'google'
          : 'password',
      createdAt: formatTodayDate(),
    );
    await doc.set(account.toMap(), SetOptions(merge: true));
    return account;
  }

  Future<Map<String, dynamic>?> getStore(String ownerId) async {
    if (!isReady || ownerId.isEmpty) return null;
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

  Future<_GoogleAuthInput> _googleAuthInput() async {
    final provider = GoogleAuthProvider()
      ..setCustomParameters(<String, String>{'prompt': 'select_account'});
    if (kIsWeb) return _GoogleAuthInput(provider: provider);

    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      return _GoogleAuthInput(
        credential: GoogleAuthProvider.credential(idToken: googleUser.authentication.idToken),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return const _GoogleAuthInput();
      }
      rethrow;
    }
  }

  Future<String?> _checkAccountStatus(User? user) async {
    if (user == null) return 'Sesi akun tidak valid. Silakan masuk ulang.';
    final account = await ensureProfile(user);
    if (account.isSuspended) {
      await signOut();
      final dur = account.suspendUntil.isNotEmpty ? ' (${account.suspendUntil})' : '';
      final reason = account.suspendReason.isNotEmpty
          ? account.suspendReason
          : 'Hubungi Admin MyPeken.';
      return 'Akun disuspend$dur: $reason';
    }
    return null;
  }

  Future<String> _suggestUniqueUsername(String raw) async {
    var base = raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (base.isEmpty) base = 'user';
    if (base.length < 3) base = 'user$base';
    if (base.length > 16) base = base.substring(0, 16);
    var candidate = base;
    for (var i = 0; i < 20; i++) {
      final snap = await _users
          .where('usernameLower', isEqualTo: candidate)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return candidate;
      final suffix = (i + 2).toString();
      final maxBase = 20 - suffix.length;
      final trimmed = base.length > maxBase ? base.substring(0, maxBase) : base;
      candidate = '$trimmed$suffix';
    }
    return 'user${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
  }
}
