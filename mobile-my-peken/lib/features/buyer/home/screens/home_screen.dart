import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../auth/screens/auth_screen.dart';
import '../../../products/data/product_categories.dart';
import '../../../products/models/product_model.dart';
import '../../../products/widgets/product_stream_builder.dart';
import '../../../seller/kyc/data/kyc_options.dart';
import '../../address/screens/address_list_screen.dart';
import '../../cart/utils/cart_guard.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String _category = 'all';
  String _sort = 'newest';

  List<Product> _filtered(List<Product> all) {
    final q = _query.trim().toLowerCase();
    final list = all.where((p) {
      if (p.isHidden) return false;
      if (_category != 'all' && p.category.toLowerCase() != _category) return false;
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
    }).toList();

    switch (_sort) {
      case 'asc':
        list.sort((a, b) => a.price.compareTo(b.price));
      case 'desc':
        list.sort((a, b) => b.price.compareTo(a.price));
      default:
        break;
    }
    return list;
  }

  void _pickLocation(AppControllers app) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Wilayah Sarbagita', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...kKabupatenSarbagita.map(
              (kab) => ListTile(
                dense: true,
                leading: const Icon(Icons.location_on, color: AppColors.brand),
                title: Text('$kab, Bali'),
                onTap: () {
                  app.auth.setLocation('$kab, Bali');
                  Navigator.pop(ctx);
                },
              ),
            ),
            const Divider(),
            ListTile(
              dense: true,
              leading: const Icon(Icons.edit_location_alt_outlined, color: AppColors.brand),
              title: const Text(
                'Masuk & Kelola Alamat',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.brand),
              ),
              trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.brand),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        InkWell(
          onTap: () {
            if (app.auth.isLoggedIn) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddressListScreen()),
              );
              return;
            }
            _pickLocation(app);
          },
          child: Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.brand),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  app.auth.isLoggedIn && app.address.activeAddress != null
                      ? 'Dikirim ke ${app.address.activeAddress!.shortLabel}'
                      : 'Dikirim ke ${app.auth.selectedLocation}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.gray),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Cari produk pasar & UMKM Bali...',
            prefixIcon: Icon(Icons.search, size: 20, color: AppColors.gray),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 3 / 1,
            child: Image.asset(
              'assets/images/dummy-banner-mypeken.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.brand,
                alignment: Alignment.center,
                child: const Text(
                  'MyPeken - Pasar Digital Lokal Bali',
                  style: TextStyle(color: AppColors.pureWhite, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: kProductCategories.map((c) {
              final active = c.slug == _category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c.label),
                  selected: active,
                  selectedColor: AppColors.brand,
                  backgroundColor: AppColors.pureWhite,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.pureWhite : AppColors.black,
                  ),
                  side: const BorderSide(color: AppColors.lightGray),
                  onSelected: (_) => setState(() => _category = c.slug),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        ProductStreamBuilder(
          service: app.productService,
          builder: (context, products) {
            final visibleProducts = products.where((p) => !p.isHidden).toList();
            final items = _filtered(visibleProducts);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${items.length} Produk Lokal',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                    DropdownButton<String>(
                      value: _sort,
                      isDense: true,
                      underline: const SizedBox.shrink(),
                      style: const TextStyle(fontSize: 12, color: AppColors.black),
                      items: const [
                        DropdownMenuItem(value: 'newest', child: Text('Terbaru')),
                        DropdownMenuItem(value: 'asc', child: Text('Termurah')),
                        DropdownMenuItem(value: 'desc', child: Text('Termahal')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _sort = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (visibleProducts.isEmpty)
                  const EmptyView(icon: Icons.inventory_2_outlined, message: 'Belum ada produk.')
                else if (items.isEmpty)
                  const EmptyView(icon: Icons.search_off, message: 'Produk tidak ditemukan.')
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (ctx, i) => _ProductGridCard(product: items[i]),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id)),
    ),
    child: AppCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ProductThumb(
              path: product.thumbnail,
              memoryBytes: product.thumbnailBytes,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            product.storeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.gray),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatRupiah(product.price),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.brand),
                ),
              ),
              InkWell(
                onTap: () => addToCartWithGuard(context: context, product: product),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_shopping_cart, size: 16, color: AppColors.pureWhite),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
