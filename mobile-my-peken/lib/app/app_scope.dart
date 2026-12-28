import 'package:flutter/material.dart';
import '../features/auth/state/auth_state.dart';
import '../features/buyer/cart/state/cart_state.dart';
import '../features/products/state/product_state.dart';
import '../features/seller/chat/state/chat_state.dart';
import '../features/seller/kyc/state/kyc_state.dart';
import '../features/wallet/state/wallet_state.dart';

class AppControllers {
  AppControllers() {
    auth.onLoggedIn = (uid) {
      kyc.bindUser(uid);
      cart.bindUser(uid);
    };
    auth.onLoggedOut = () {
      kyc.reset();
      cart.reset();
    };
  }

  final AuthState auth = AuthState();
  final ProductState products = ProductState();
  final CartState cart = CartState();
  final KycState kyc = KycState();
  final WalletState wallet = WalletState();
  final ChatState chat = ChatState();

  late final Listenable listenable = Listenable.merge([
    auth,
    products,
    cart,
    kyc,
    wallet,
    chat,
  ]);

  void dispose() {
    auth.dispose();
    products.dispose();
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
