import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../widgets/cart_item_tile.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onBrowseProducts});

  final VoidCallback? onBrowseProducts;

  @override
  Widget build(BuildContext context) {
    final cart = AppScope.of(context).cart;

    if (cart.items.isEmpty) {
      return EmptyView(
        icon: Icons.shopping_cart_outlined,
        message: 'Keranjang kamu masih kosong.\nYuk belanja produk UMKM Bali!',
        actionLabel: 'Lihat Produk',
        onAction: onBrowseProducts,
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront, size: 18, color: AppColors.brand),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      cart.items.first.storeName,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ),
                  TextButton(
                    onPressed: cart.clear,
                    child: const Text(
                      'Kosongkan',
                      style: TextStyle(color: AppColors.highlight, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...cart.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CartItemTile(
                    item: item,
                    editable: true,
                    onIncrease: () => cart.updateQty(item.key, 1),
                    onDecrease: () => cart.updateQty(item.key, -1),
                    onRemove: () => cart.remove(item.key),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppColors.pureWhite,
            border: Border(top: BorderSide(color: AppColors.lightGray)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total (${cart.totalQty} barang)',
                      style: const TextStyle(fontSize: 12, color: AppColors.gray),
                    ),
                    Text(
                      formatRupiah(cart.totalPrice),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                ),
                child: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
