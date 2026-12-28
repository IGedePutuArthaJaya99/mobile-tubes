import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/services/address_firestore_service.dart';
import '../../../../core/utils/formatters.dart';
import '../models/user_address.dart';

class AddressState extends ChangeNotifier {
  AddressState({AddressFirestoreService? service})
    : _service = service ?? AddressFirestoreService();

  final AddressFirestoreService _service;
  final List<UserAddress> _addresses = [];
  StreamSubscription<List<UserAddress>>? _sub;

  String _userId = '';
  String? _selectedAddressId;
  bool _loading = false;
  int _localIdSeq = 0;

  List<UserAddress> get addresses => List.unmodifiable(_addresses);
  bool get isLoading => _loading;
  bool get hasAddresses => _addresses.isNotEmpty;

  UserAddress? get primaryAddress {
    if (_addresses.isEmpty) return null;
    for (final item in _addresses) {
      if (item.isPrimary) return item;
    }
    return _addresses.first;
  }

  UserAddress? get activeAddress {
    if (_addresses.isEmpty) return null;
    if (_selectedAddressId != null) {
      for (final item in _addresses) {
        if (item.id == _selectedAddressId) return item;
      }
    }
    return primaryAddress;
  }

  String? get selectedAddressId => activeAddress?.id;

  bool get _useRemote => _service.isReady && _userId.isNotEmpty;

  void _sortLocal() {
    final sorted = AddressFirestoreService.sortAddresses(_addresses);
    _addresses
      ..clear()
      ..addAll(sorted);
  }

  void _clearPrimaryFlags({String? exceptId}) {
    for (var i = 0; i < _addresses.length; i++) {
      final item = _addresses[i];
      if (item.id != exceptId && item.isPrimary) {
        _addresses[i] = item.copyWith(isPrimary: false);
      }
    }
  }

  void bindUser(String userId) {
    _sub?.cancel();
    _sub = null;
    _addresses.clear();
    _selectedAddressId = null;
    _userId = userId;
    _loading = false;

    if (userId.isEmpty || !_service.isReady) {
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    _sub = _service.watchAddresses(userId).listen(
      (remote) {
        _addresses
          ..clear()
          ..addAll(remote);
        final keepsSelection = _selectedAddressId != null &&
            _addresses.any((item) => item.id == _selectedAddressId);
        if (!keepsSelection) {
          _selectedAddressId = primaryAddress?.id;
        }
        _loading = false;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        notifyListeners();
      },
    );
  }

  void selectAddress(String addressId) {
    if (!_addresses.any((item) => item.id == addressId)) return;
    _selectedAddressId = addressId;
    notifyListeners();
  }

  Future<String?> addAddress(UserAddress draft) async {
    final shouldBePrimary = _addresses.isEmpty || draft.isPrimary;
    final address = draft.copyWith(
      userId: draft.userId.isNotEmpty ? draft.userId : _userId,
      isPrimary: shouldBePrimary,
      createdAt: draft.createdAt.isNotEmpty ? draft.createdAt : formatNowStamp(),
    );

    if (_useRemote) {
      final res = await _service.createAddress(address);
      if (res.error != null) return res.error;
      if (address.isPrimary || _selectedAddressId == null) {
        _selectedAddressId = res.id;
        notifyListeners();
      }
      return null;
    }

    final id = address.id.isNotEmpty
        ? address.id
        : 'addr-${DateTime.now().microsecondsSinceEpoch}-${_localIdSeq++}';
    if (address.isPrimary) {
      _clearPrimaryFlags();
    }
    _addresses.add(address.copyWith(id: id));
    _sortLocal();
    if (address.isPrimary || _selectedAddressId == null) {
      _selectedAddressId = id;
    }
    notifyListeners();
    return null;
  }

  Future<String?> updateAddress(UserAddress updated) async {
    final hasOtherPrimary = _addresses.any(
      (item) => item.id != updated.id && item.isPrimary,
    );
    final normalized = updated.copyWith(
      userId: updated.userId.isNotEmpty ? updated.userId : _userId,
      isPrimary: hasOtherPrimary ? updated.isPrimary : true,
    );

    if (_useRemote) {
      final err = await _service.updateAddress(normalized);
      if (err == null && normalized.isPrimary) {
        _selectedAddressId = normalized.id;
        notifyListeners();
      }
      return err;
    }

    final idx = _addresses.indexWhere((item) => item.id == normalized.id);
    if (idx < 0) return 'Alamat tidak ditemukan.';
    if (normalized.isPrimary) {
      _clearPrimaryFlags(exceptId: normalized.id);
    }
    _addresses[idx] = normalized;
    _sortLocal();
    if (normalized.isPrimary) {
      _selectedAddressId = normalized.id;
    }
    notifyListeners();
    return null;
  }

  Future<String?> setPrimaryAddress(String addressId) async {
    if (!_addresses.any((item) => item.id == addressId)) {
      return 'Alamat tidak ditemukan.';
    }

    if (_useRemote) {
      final err = await _service.setPrimaryAddress(
        userId: _userId,
        addressId: addressId,
      );
      if (err == null) {
        _selectedAddressId = addressId;
        notifyListeners();
      }
      return err;
    }

    for (var i = 0; i < _addresses.length; i++) {
      final item = _addresses[i];
      _addresses[i] = item.copyWith(isPrimary: item.id == addressId);
    }
    _sortLocal();
    _selectedAddressId = addressId;
    notifyListeners();
    return null;
  }

  Future<String?> deleteAddress(String addressId) async {
    final idx = _addresses.indexWhere((item) => item.id == addressId);
    if (idx < 0) return 'Alamat tidak ditemukan.';

    if (_useRemote) {
      final err = await _service.deleteAddress(
        userId: _userId,
        addressId: addressId,
      );
      if (err == null && _selectedAddressId == addressId) {
        _selectedAddressId = null;
        notifyListeners();
      }
      return err;
    }

    final removed = _addresses.removeAt(idx);
    if (removed.isPrimary && _addresses.isNotEmpty) {
      _sortLocal();
      _addresses[0] = _addresses[0].copyWith(isPrimary: true);
    }
    if (_selectedAddressId == addressId) {
      _selectedAddressId = primaryAddress?.id;
    }
    notifyListeners();
    return null;
  }

  void reset() {
    _sub?.cancel();
    _sub = null;
    _userId = '';
    _selectedAddressId = null;
    _loading = false;
    _addresses.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
