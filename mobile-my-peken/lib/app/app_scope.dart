import 'package:flutter/material.dart';
import '../core/services/product_firestore_service.dart';
import '../features/auth/state/auth_state.dart';
import '../features/buyer/address/state/address_state.dart';
import '../features/buyer/cart/state/cart_state.dart';
import '../features/seller/chat/state/chat_state.dart';
import '../features/seller/kyc/state/kyc_state.dart';
import '../features/wallet/state/wallet_state.dart';

class AppControllers {
  AppControllers() {
    auth.onLoggedIn = (uid) {
      kyc.bindUser(uid);
      cart.bindUser(uid);
      address.bindUser(uid);
    };
    auth.onLoggedOut = () {
      kyc.reset();
      cart.reset();
      address.reset();
    };
  }

  final AuthState auth = AuthState();
  final ProductFirestoreService productService = ProductFirestoreService();
  final AddressState address = AddressState();
  final CartState cart = CartState();
  final KycState kyc = KycState();
  final WalletState wallet = WalletState();
  final ChatState chat = ChatState();

  late final Listenable listenable = Listenable.merge([
    auth,
    address,
    cart,
    kyc,
    wallet,
    chat,
  ]);

  void dispose() {
    auth.dispose();
    address.dispose();
    cart.dispose();
    kyc.dispose();
    wallet.dispose();
    chat.dispose();
  }
}

class AppScope extends InheritedNotifier<Listenable> {
  AppScope({
    super.key,
    required this.controllers,
    required super.child,
  }) : super(notifier: controllers.listenable);

  final AppControllers controllers;

  static AppControllers of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree');
    return scope!.controllers;
  }
}
