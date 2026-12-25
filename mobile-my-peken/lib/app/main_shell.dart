import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/screens/auth_screen.dart';
import '../features/buyer/cart/screens/cart_screen.dart';
import '../features/buyer/home/screens/home_screen.dart';
import '../features/buyer/wallet/screens/buyer_wallet_screen.dart';
import '../features/seller/chat/screens/seller_chat_screen.dart';
import '../features/seller/dashboard/screens/seller_dashboard_screen.dart';
import '../features/seller/products/screens/etalase_screen.dart';
import '../features/seller/wallet/screens/seller_wallet_screen.dart';
import 'account_tab.dart';
import 'app_scope.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _buyerIndex = 0;
  int _sellerIndex = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isSeller = app.auth.isSellerMode;

    final buyerPages = [
      const HomeScreen(),
      CartScreen(onBrowseProducts: () => setState(() => _buyerIndex = 0)),
      const BuyerWalletScreen(),
      AccountTab(
        onOpenSeller: () {
          app.auth.setSellerMode(true);
          setState(() => _sellerIndex = 0);
        },
        onGoShopping: () => setState(() => _buyerIndex = 0),
      ),
    ];

    final sellerPages = [
      SellerDashboardScreen(onSwitchTab: (i) => setState(() => _sellerIndex = i)),
      const EtalaseScreen(),
      const SellerWalletScreen(),
      const SellerChatScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'MyPeken',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
            ),
            if (isSeller) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.cta.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Seller',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.black),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (isSeller)
            TextButton.icon(
              onPressed: () {
                app.auth.setSellerMode(false);
                setState(() => _buyerIndex = 0);
              },
              icon: const Icon(Icons.shopping_bag_outlined, size: 17, color: AppColors.brand),
              label: const Text('Pembeli', style: TextStyle(color: AppColors.brand, fontSize: 12)),
            )
          else if (!app.auth.isLoggedIn)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              ),
              child: const Text(
                'Masuk',
                style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
      body: isSeller ? sellerPages[_sellerIndex] : buyerPages[_buyerIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: isSeller ? _sellerIndex : _buyerIndex,
        onDestinationSelected: (i) => setState(() {
          if (isSeller) {
            _sellerIndex = i;
          } else {
            _buyerIndex = i;
          }
        }),
        destinations: isSeller
            ? const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Etalase',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'Dompet',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: 'Chat',
                ),
              ]
            : [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: _CartBadgeIcon(count: app.cart.totalQty, selected: false),
                  selectedIcon: _CartBadgeIcon(count: app.cart.totalQty, selected: true),
                  label: 'Keranjang',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'Dompet',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Akun',
                ),
              ],
      ),
    );
  }
}

class _CartBadgeIcon extends StatelessWidget {
  const _CartBadgeIcon({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: count > 0,
    backgroundColor: AppColors.highlight,
    label: Text('$count'),
    child: Icon(selected ? Icons.shopping_cart : Icons.shopping_cart_outlined),
  );
}
