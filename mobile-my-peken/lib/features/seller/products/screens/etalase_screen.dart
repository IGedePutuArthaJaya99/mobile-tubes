import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../products/widgets/product_stream_builder.dart';
import 'product_form_screen.dart';

class EtalaseScreen extends StatefulWidget {
  const EtalaseScreen({super.key});

  @override
  State<EtalaseScreen> createState() => _EtalaseScreenState();
}

class _EtalaseScreenState extends State<EtalaseScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final q = _query.trim().toLowerCase();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.pureWhite,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Cari produk di etalase...',
              prefixIcon: Icon(Icons.search, size: 20, color: AppColors.gray),
            ),
          ),
          const SizedBox(height: 12),
          ProductStreamBuilder(
            service: app.productService,
            builder: (context, products) {
              final list = products.where((p) {
                if (q.isEmpty) return true;
                return p.title.toLowerCase().contains(q) ||
                    p.category.toLowerCase().contains(q);
              }).toList();

              if (products.isEmpty) {
                return const EmptyView(
                  icon: Icons.inventory_2_outlined,
                  message: 'Belum ada produk di etalase.',
                );
              }
              if (list.isEmpty) {
                return const EmptyView(
                  icon: Icons.search_off,
                  message: 'Produk tidak ditemukan di etalase.',
                );
              }
              return Column(
                children: list
                    .map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ProductThumb(
                                path: p.thumbnail,
                                memoryBytes: p.thumbnailBytes,
                                width: 64,
                                height: 64,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            p.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                          ),
                                        ),
                                        if (p.isHidden) const StatusBadge(status: 'hidden'),
                                      ],
                                    ),
                                    Text(
                                      '${p.category} | Stok: ${p.stock}',
                                      style: const TextStyle(fontSize: 11, color: AppColors.gray),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatRupiah(p.price),
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brand),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Edit'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
