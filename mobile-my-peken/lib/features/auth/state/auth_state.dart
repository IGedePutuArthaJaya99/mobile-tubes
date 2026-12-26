import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/auth_firestore_service.dart';
import '../../../core/utils/formatters.dart';
import '../models/user_account.dart';

class AuthState extends ChangeNotifier {
  final _service = AuthFirestoreService();
  final List<UserAccount> _accounts = [];

  StreamSubscription<UserAccount?>? _userSub;
  StreamSubscription<Map<String, dynamic>?>? _storeSub;
  VoidCallback? onLoggedOut;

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
  bool get isSeller => currentUser?.isSeller ?? false;
  String get roleLabel => currentUser?.roleLabel ?? 'Pembeli';
  List<UserAccount> get registeredAccounts => List.unmodifiable(_accounts);

  String? register({
    required String username,
    required String phone,
    required String password,
  }) {
    final cleanUser = username.trim();
    final cleanPhone = phone.trim();
    final userExists = _accounts.any(
      (a) => a.username.toLowerCase() == cleanUser.toLowerCase(),
    );
    if (userExists) return 'Username sudah terdaftar. Gunakan username lain.';

    final phoneExists = _accounts.any((a) => a.phone == cleanPhone);
    if (phoneExists) return 'Nomor telepon sudah terdaftar.';

    _accounts.add(
      UserAccount(
        id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        username: cleanUser,
        phone: cleanPhone,
        password: password,
        isSeller: false,
        status: 'active',
        createdAt: formatTodayDate(),
      ),
    );
    notifyListeners();
    return null;
  }

  Future<String?> registerAsync({
    required String username,
    required String phone,
    required String password,
  }) async {
    if (_service.isReady) {
      return _service.register(username: username, phone: phone, password: password);
    }
    return register(username: username, phone: phone, password: password);
  }

  String? login({required String username, required String password}) {
    final cleanUser = username.trim();
    final idx = _accounts.indexWhere(
      (a) => a.username.toLowerCase() == cleanUser.toLowerCase(),
    );
    if (idx < 0) return 'Username belum terdaftar. Silakan daftar terlebih dahulu.';

    final account = _accounts[idx];
    if (account.password != password) return 'Username atau password salah.';
    if (account.isSuspended) {
      final reason = account.suspendReason.isNotEmpty
          ? account.suspendReason
          : 'Hubungi Admin MyPeken.';
      return 'Akun disuspend: $reason';
    }

    currentUser = account;
    isSellerMode = false;
    lastKickMessage = '';
    notifyListeners();
    return null;
  }

  void _applyStoreData(Map<String, dynamic>? data) {
    final suspended = data != null && data['status'] == 'suspended';
    storeSuspended = suspended;
    storeSuspendUntil = suspended ? (data['suspendUntil'] ?? '').toString() : '';
    storeSuspendReason = suspended ? (data['suspendReason'] ?? '').toString() : '';
    if (suspended && isSellerMode) isSellerMode = false;
  }

  Future<String?> loginAsync({required String username, required String password}) async {
    if (!_service.isReady) {
      return login(username: username, password: password);
    }
    final res = await _service.login(username: username, password: password);
    if (res.error != null || res.user == null) return res.error ?? 'Gagal masuk.';
    currentUser = res.user;
    isSellerMode = false;
    lastKickMessage = '';
    if (res.user!.isSeller) {
      _applyStoreData(await _service.getStore(res.user!.id));
    } else {
      _applyStoreData(null);
    }
    _bindRealtime(res.user!.id);
    notifyListeners();
    return null;
  }

  void _bindRealtime(String uid) {
    _cancelListeners();
    _userSub = _service.watchUser(uid).listen(
      (user) {
        if (user == null) {
          lastKickMessage = 'Akun kamu telah dihapus atau dinonaktifkan oleh Admin.';
          logout();
          return;
        }
        if (user.isSuspended) {
          final dur = user.suspendUntil.isNotEmpty ? ' (${user.suspendUntil})' : '';
          final reason = user.suspendReason.isNotEmpty ? user.suspendReason : 'Hubungi Admin.';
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
    final updated = user.copyWith(isSeller: true);
    currentUser = updated;
    final idx = _accounts.indexWhere((a) => a.id == user.id);
    if (idx >= 0) _accounts[idx] = updated;
    notifyListeners();
  }

  void logout() {
    _cancelListeners();
    currentUser = null;
    isSellerMode = false;
    storeSuspended = false;
    storeSuspendUntil = '';
    storeSuspendReason = '';
    onLoggedOut?.call();
    notifyListeners();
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
    _cancelListeners();
    super.dispose();
  }
}
