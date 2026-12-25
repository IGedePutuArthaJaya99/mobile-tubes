import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/screens/auth_screen.dart';
import '../../../products/models/product_model.dart';
import '../models/cart_item.dart';

Future<bool> addToCartWithGuard({
  required BuildContext context,
  required Product product,
  ProductVariant? variant,
  int qty = 1,
  String? note,
}) async {
  final app = AppScope.of(context);
  if (!app.auth.isLoggedIn) {
    final loggedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
    if (loggedIn != true || !context.mounted) return false;
  }

  final v = variant ?? (product.variants.isNotEmpty ? product.variants.first : null);
  final item = CartItem(
    key: '${product.id}-${v?.id ?? 'default'}',
    productId: product.id,
    title: product.title,
    thumbnail: product.thumbnail,
    thumbnailBytes: product.thumbnailBytes,
    unitPrice: product.price + (v?.priceDelta ?? 0),
    qty: qty,
    storeName: product.storeName,
    variantName: v?.name,
    note: note,
  );

  final added = app.cart.add(item);
  if (!added && context.mounted) {
    final replace = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Toko di Keranjang?'),
        content: Text(
          'Keranjang hanya mendukung 1 toko per checkout. Ganti isi keranjang dengan produk dari ${product.storeName}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ganti')),
        ],
      ),
    );
    if (replace == true) {
      app.cart.add(item, replaceStore: true);
    } else {
      return false;
    }
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} ditambahkan ke keranjang'),
        backgroundColor: AppColors.brand,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  return true;
}
