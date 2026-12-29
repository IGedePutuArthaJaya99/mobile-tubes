import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/admin_firestore_service.dart';
import '../../kyc_approval/models/kyc_request.dart';
import '../data/admin_seed.dart';
import '../models/managed_store.dart';
import '../models/managed_user.dart';

class AdminState extends ChangeNotifier {
  AdminState() {
    if (_service.isReady) {
      _startRealtime();
    } else {
      kycList.addAll(seedKycRequests());
      users.addAll(seedUsers());
      stores.addAll(seedStores());
    }
  }

  final _service = AdminFirestoreService();
  final List<KycRequest> kycList = [];
  final List<ManagedUser> users = [];
  final List<ManagedStore> stores = [];

  StreamSubscription<List<KycRequest>>? _kycSub;
  StreamSubscription<List<ManagedUser>>? _userSub;
  StreamSubscription<List<ManagedStore>>? _storeSub;

  bool get isFirebaseReady => _service.isReady;
  AdminFirestoreService get service => _service;
  int get pendingCount => kycList.where((k) => k.status == KycStatus.pending).length;
  int get approvedCount => kycList.where((k) => k.status == KycStatus.approved).length;
  int get rejectedCount => kycList.where((k) => k.status == KycStatus.rejected).length;

  void _startRealtime() {
    _kycSub = _service.watchKycList().listen(setKycList, onError: (_) {});
    _userSub = _service.watchUsers().listen(setUsers, onError: (_) {});
    _storeSub = _service.watchStores().listen(setStores, onError: (_) {});
  }

  void setKycList(List<KycRequest> items) {
    kycList
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void setUsers(List<ManagedUser> items) {
    users
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void setStores(List<ManagedStore> items) {
    stores
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  Future<void> approveKyc(String kycId) async {
    final idx = kycList.indexWhere((k) => k.id == kycId);
    if (idx < 0) return;
    final req = kycList[idx];
    if (req.status != KycStatus.pending) return;

    if (_service.isReady) {
      await _service.approveKyc(req);
      return;
    }

    kycList[idx] = req.copyWith(status: KycStatus.approved, rejectionReason: '');
    final userIdx = users.indexWhere((u) => u.id == req.userId);
    if (userIdx >= 0) users[userIdx] = users[userIdx].copyWith(isSeller: true);

    final storeExists = stores.any((s) => s.ownerId == req.userId);
    if (!storeExists) {
      stores.insert(
        0,
        ManagedStore(
          id: 'str-${DateTime.now().millisecondsSinceEpoch}',
          ownerId: req.userId,
          ownerUsername: req.ownerUsername,
          namaToko: req.namaToko,
          nomorTelepon: req.nomorTelepon,
          kabupaten: req.kabupaten,
          alamatLengkap: req.alamatLengkap,
          logoBase64: req.logoBase64,
          status: 'active',
          createdAt: req.createdAt,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> rejectKyc(String kycId, String reason) async {
    if (_service.isReady) {
      await _service.rejectKyc(kycId, reason);
      return;
    }
    final idx = kycList.indexWhere((k) => k.id == kycId);
    if (idx < 0) return;
    kycList[idx] = kycList[idx].copyWith(
      status: KycStatus.rejected,
      rejectionReason: reason.trim(),
    );
    notifyListeners();
  }

  Future<void> suspendUser({
    required String userId,
    required String type,
    required String until,
    required String reason,
  }) async {
    if (_service.isReady) {
      await _service.updateModeration(
        collection: 'users',
        docId: userId,
        status: 'suspended',
        type: type,
        until: until,
        reason: reason,
      );
      return;
    }
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx < 0) return;
    users[idx] = users[idx].copyWith(
      status: 'suspended',
      suspendType: type,
      suspendUntil: until,
      suspendReason: reason.trim(),
    );
    notifyListeners();
  }

  Future<void> activateUser(String userId) async {
    if (_service.isReady) {
      await _service.updateModeration(collection: 'users', docId: userId, status: 'active');
      return;
    }
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx < 0) return;
    users[idx] = users[idx].copyWith(
      status: 'active',
      suspendType: '',
      suspendUntil: '',
      suspendReason: '',
    );
    notifyListeners();
  }

  Future<void> suspendStore({
    required String storeId,
    required String type,
    required String until,
    required String reason,
  }) async {
    if (_service.isReady) {
      await _service.updateModeration(
        collection: 'stores',
        docId: storeId,
        status: 'suspended',
        type: type,
        until: until,
        reason: reason,
      );
      return;
    }
    final idx = stores.indexWhere((s) => s.id == storeId);
    if (idx < 0) return;
    stores[idx] = stores[idx].copyWith(
      status: 'suspended',
      suspendType: type,
      suspendUntil: until,
      suspendReason: reason.trim(),
    );
    notifyListeners();
  }

  Future<void> activateStore(String storeId) async {
    if (_service.isReady) {
      await _service.updateModeration(collection: 'stores', docId: storeId, status: 'active');
      return;
    }
    final idx = stores.indexWhere((s) => s.id == storeId);
    if (idx < 0) return;
    stores[idx] = stores[idx].copyWith(
      status: 'active',
      suspendType: '',
      suspendUntil: '',
      suspendReason: '',
    );
    notifyListeners();
  }

  Future<void> deleteUser(String userId) async {
    if (_service.isReady) {
      await _service.deleteUser(userId);
      return;
    }
    users.removeWhere((u) => u.id == userId);
    stores.removeWhere((s) => s.ownerId == userId || s.id == userId);
    kycList.removeWhere((k) => k.userId == userId || k.id == userId);
    notifyListeners();
  }

  Future<void> deleteStore(ManagedStore store) async {
    if (_service.isReady) {
      await _service.deleteStore(store);
      return;
    }
    stores.removeWhere((s) => s.id == store.id);
    kycList.removeWhere((k) => k.id == store.id || (store.ownerId.isNotEmpty && k.userId == store.ownerId));
    if (store.ownerId.isNotEmpty) {
      final idx = users.indexWhere((u) => u.id == store.ownerId);
      if (idx >= 0) users[idx] = users[idx].copyWith(isSeller: false);
    }
    notifyListeners();
  }

// bersih nersih saat apk di close
  @override
  void dispose() {
    _kycSub?.cancel();
    _userSub?.cancel();
    _storeSub?.cancel();
    super.dispose();
  }
}
