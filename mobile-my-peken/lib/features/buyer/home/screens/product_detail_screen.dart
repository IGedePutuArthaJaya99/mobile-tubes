import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/services/product_firestore_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../products/models/product_model.dart';
import '../../cart/screens/checkout_screen.dart';
import '../../cart/utils/cart_guard.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _imageIndex = 0;
  int _variantIndex = 0;
  int _qty = 1;
  bool _following = false;
  ProductFirestoreService? _productService;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _productStream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = AppScope.of(context).productService;
    if (_productService != service) {
      _productService = service;
      _productStream = service.getProductById(widget.productId);
    }
  }

  @override
  void didUpdateWidget(covariant ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId && _productService != null) {
      _productStream = _productService!.getProductById(widget.productId);
    }
  }

  void _openReviewSheet(Product product, String? variantName) {
    final service = AppScope.of(context).productService;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _ReviewSheetBody(
        onSubmit: (review) => service.updateProductReviews(product.id, [
          review,
          ...product.reviews,
        ]),
        variantName: variantName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _productStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Produk')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Produk')),
            body: const EmptyView(
              icon: Icons.error_outline,
              message: 'Terjadi kesalahan saat memuat produk.',
            ),
          );
        }
        final doc = snapshot.data;
        if (doc == null || !doc.exists || doc.data() == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Produk')),
            body: const EmptyView(
              icon: Icons.error_outline,
              message: 'Produk tidak ditemukan.',
            ),
          );
        }

        final product = Product.fromMap(doc.data()!, id: doc.id);
        final gallery = product.gallery;
        final activeVariant = product.variants.isNotEmpty
            ? product.variants[_variantIndex.clamp(
                0,
                product.variants.length - 1,
              )]
            : null;
        final unitPrice = product.price + (activeVariant?.priceDelta ?? 0);
        final stock = (activeVariant?.stock ?? product.stock).clamp(1, 9999);
        final safeQty = _qty.clamp(1, stock);

        return Scaffold(
          appBar: AppBar(title: const Text('Detail Produk')),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              AppCard(
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.25,
                      child: ProductThumb(
                        path: gallery[_imageIndex % gallery.length],
                        memoryBytes: _imageIndex == 0
                            ? product.thumbnailBytes
                            : null,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    if (gallery.length > 1 &&
                        product.thumbnailBytes == null) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          gallery.length,
                          (i) => GestureDetector(
                            onTap: () => setState(() => _imageIndex = i),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: i == _imageIndex
                                      ? AppColors.brand
                                      : AppColors.lightGray,
                                  width: i == _imageIndex ? 2 : 1,
                                ),
                              ),
                              child: ProductThumb(
                                path: gallery[i],
                                width: 44,
                                height: 44,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.hook,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: AppColors.cta),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${product.averageRating.toStringAsFixed(1)} (${product.reviews.length} ulasan) | Terjual ${product.sellQuantity}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatRupiah(unitPrice),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brand,
                      ),
                    ),
                    if (product.variants.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 10),
                      const Text(
                        'Pilih Varian',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(product.variants.length, (i) {
                          final v = product.variants[i];
                          final selected = i == _variantIndex;
                          return ChoiceChip(
                            label: Text(v.name),
                            selected: selected,
                            selectedColor: AppColors.brand,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? AppColors.pureWhite
                                  : AppColors.black,
                            ),
                            onSelected: (_) => setState(() {
                              _variantIndex = i;
                              _qty = 1;
                            }),
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Stok tersedia: $stock | Berat: ${product.weightGram}g | SKU: ${product.sku}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.description,
                      style: const TextStyle(fontSize: 13, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.brand,
                      child: Icon(Icons.storefront, color: AppColors.pureWhite),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.storeName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            'Pasar Badung, Denpasar | Proses ~2 Jam',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() => _following = !_following),
                      child: Text(_following ? 'Mengikuti' : '+ Ikuti'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ulasan Pembeli (${product.reviews.length})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _openReviewSheet(product, activeVariant?.name),
                          child: const Text('Tulis Ulasan'),
                        ),
                      ],
                    ),
                    if (product.reviews.isEmpty)
                      const Text(
                        'Belum ada ulasan untuk produk ini.',
                        style: TextStyle(fontSize: 12, color: AppColors.gray),
                      )
                    else
                      ...product.reviews.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.reviewerName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${'★' * r.rating} - ${r.date}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.cta,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                r.comment,
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 8),
                              const Divider(),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.pureWhite,
              border: Border(top: BorderSide(color: AppColors.lightGray)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: safeQty > 1
                      ? () => setState(() => _qty = safeQty - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$safeQty',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  onPressed: safeQty < stock
                      ? () => setState(() => _qty = safeQty + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => addToCartWithGuard(
                      context: context,
                      product: product,
                      variant: activeVariant,
                      qty: safeQty,
                    ),
                    child: const Text(
                      '+ Keranjang',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final ok = await addToCartWithGuard(
                        context: context,
                        product: product,
                        variant: activeVariant,
                        qty: safeQty,
                      );
                      if (ok && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      }
                    },
                    child: const Text('Beli'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReviewSheetBody extends StatefulWidget {
  const _ReviewSheetBody({required this.onSubmit, this.variantName});

  final Future<void> Function(ProductReview review) onSubmit;
  final String? variantName;

  @override
  State<_ReviewSheetBody> createState() => _ReviewSheetBodyState();
}

class _ReviewSheetBodyState extends State<_ReviewSheetBody> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;
  String? _err;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSubmitting) return;
    if (_nameCtrl.text.trim().length < 3 ||
        !isValidEmail(_emailCtrl.text) ||
        _commentCtrl.text.trim().length < 10) {
      setState(
        () => _err =
            'Isi nama (>=3 huruf), email valid, dan ulasan (>=10 huruf).',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _err = null;
    });
    try {
      await widget.onSubmit(
        ProductReview(
          reviewerName: _nameCtrl.text.trim(),
          reviewerEmail: _emailCtrl.text.trim(),
          rating: _rating,
          comment: _commentCtrl.text.trim(),
          date: formatTodayDate(),
          variantName: widget.variantName,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _err = 'Gagal mengirim ulasan. Periksa koneksi internet kamu.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      18,
      18,
      18,
      MediaQuery.of(context).viewInsets.bottom + 18,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Tulis Ulasan Produk',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            5,
            (i) => IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _rating = i + 1),
              icon: Icon(
                Icons.star,
                color: i < _rating ? AppColors.cta : AppColors.lightGray,
              ),
            ),
          ),
        ),
        LabeledField(label: 'Nama Lengkap', controller: _nameCtrl),
        const SizedBox(height: 8),
        LabeledField(
          label: 'Email',
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 8),
        LabeledField(
          label: 'Komentar (min. 10 karakter)',
          controller: _commentCtrl,
          maxLines: 3,
        ),
        if (_err != null) ...[
          const SizedBox(height: 6),
          Text(
            _err!,
            style: const TextStyle(fontSize: 12, color: AppColors.highlight),
          ),
        ],
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _save,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.pureWhite,
                  ),
                )
              : const Text('Kirim Ulasan'),
        ),
      ],
    ),
  );
}
