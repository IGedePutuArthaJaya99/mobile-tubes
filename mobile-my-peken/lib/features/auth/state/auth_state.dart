import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../core/services/auth_firestore_service.dart';
import '../models/user_account.dart';

class AuthState extends ChangeNotifier {
  AuthState() {
    if (_service.isReady) _startAuthStream();
  }

  final _service = AuthFirestoreService();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserAccount?>? _userSub;
  StreamSubscription<Map<String, dynamic>?>? _storeSub;
  String? _boundUid;
  VoidCallback? onLoggedOut;
  ValueChanged<String>? onLoggedIn;

  UserAccount? currentUser;
  bool isSellerMode = false;
  bool storeSuspended = false;
  String storeSuspendUntil = '';
  String storeSuspendReason = '';
  String lastKickMessage = '';
  String selectedLocation = 'Denpasar, Bali';

  bool get isLoggedIn => currentUser != null;
  String get userId => currentUser?.id ?? '';
  String get userName => currentUser?.username ?? 'Tamu MyPeken';
  String get userPhone => currentUser?.phone ?? '';
  String get userEmail => currentUser?.email ?? '';
  bool get isSeller => currentUser?.isSeller ?? false;
  String get roleLabel => currentUser?.roleLabel ?? 'Pembeli';

  void _startAuthStream() {
    _authSub = _service.authStateChanges().listen(
      _onAuthUserChanged,
      onError: (_) {},
    );
  }

  Future<void> _onAuthUserChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _boundUid = null;
      _cancelListeners();
      if (currentUser != null) {
        currentUser = null;
        isSellerMode = false;
        storeSuspended = false;
        storeSuspendUntil = '';
        storeSuspendReason = '';
        onLoggedOut?.call();
        notifyListeners();
      }
      return;
    }
    if (_boundUid == firebaseUser.uid && currentUser != null) return;

    UserAccount account;
    try {
      account = await _service.ensureProfile(firebaseUser);
    } catch (_) {
      return;
    }
    if (_service.currentAuthUser?.uid != firebaseUser.uid) return;

    if (account.isSuspended) {
      final dur = account.suspendUntil.isNotEmpty ? ' (${account.suspendUntil})' : '';
      final reason = account.suspendReason.isNotEmpty
          ? account.suspendReason
          : 'Hubungi Admin MyPeken.';
      lastKickMessage = 'Akun disuspend$dur: $reason';
      await _service.signOut();
      return;
    }

    currentUser = account;
    isSellerMode = false;
    lastKickMessage = '';
    _applyStoreData(await _service.getStore(account.id));
    _bindRealtime(account.id);
    onLoggedIn?.call(account.id);
    notifyListeners();
  }

  Future<String?> registerAsync({
    required String username,
    required String phone,
    required String email,
    required String password,
  }) => _service.register(
    username: username,
    phone: phone,
    email: email,
    password: password,
  );

  Future<String?> loginAsync({required String email, required String password}) =>
      _service.login(email: email, password: password);

  Future<GoogleSignInResult> signInWithGoogleAsync() => _service.signInWithGoogle();

  Future<String?> linkGoogleAsync() => _service.linkGoogle();

  Future<String?> linkEmailPasswordAsync({
    required String email,
    required String password,
  }) => _service.linkEmailPassword(email: email, password: password);

  void _applyStoreData(Map<String, dynamic>? data) {
    final suspended = data != null && data['status'] == 'suspended';
    storeSuspended = suspended;
    storeSuspendUntil = suspended ? (data['suspendUntil'] ?? '').toString() : '';
    storeSuspendReason = suspended ? (data['suspendReason'] ?? '').toString() : '';
    if (suspended && isSellerMode) isSellerMode = false;
  }

  void _bindRealtime(String uid) {
    if (_boundUid == uid) return;
    _cancelListeners();
    _boundUid = uid;
    _userSub = _service.watchUser(uid).listen(
      (user) {
        if (user == null) {
          lastKickMessage = 'Akun kamu telah dihapus atau dinonaktifkan oleh Admin.';
          logout();
          return;
        }
        if (user.isSuspended) {
          final dur = user.suspendUntil.isNotEmpty ? ' (${user.suspendUntil})' : '';
          final reason = user.suspendReason.isNotEmpty
              ? user.suspendReason
              : 'Hubungi Admin.';
          lastKickMessage = 'Akun disuspend$dur: $reason';
          logout();
          return;
        }
        currentUser = user;
        if (!user.isSeller) isSellerMode = false;
        notifyListeners();
      },
      onError: (_) {},
    );

    _storeSub = _service.watchStore(uid).listen(
      (data) {
        _applyStoreData(data);
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void _cancelListeners() {
    _userSub?.cancel();
    _storeSub?.cancel();
    _userSub = null;
    _storeSub = null;
  }

  void setUser(UserAccount? user) {
    currentUser = user;
    if (user == null || !user.isSeller) isSellerMode = false;
    notifyListeners();
  }

  void promoteToSeller() {
    final user = currentUser;
    if (user == null || user.isSeller) return;
    currentUser = user.copyWith(isSeller: true);
    notifyListeners();
  }

  Future<void> logout() async {
    _boundUid = null;
    _cancelListeners();
    currentUser = null;
    isSellerMode = false;
    storeSuspended = false;
    storeSuspendUntil = '';
    storeSuspendReason = '';
    onLoggedOut?.call();
    notifyListeners();
    await _service.signOut();
  }

  void setSellerMode(bool value) {
    if (value && (!isSeller || storeSuspended)) return;
    isSellerMode = value;
    notifyListeners();
  }

  void setLocation(String location) {
    selectedLocation = location;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _cancelListeners();
    super.dispose();
  }
}
