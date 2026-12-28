import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/services/product_firestore_service.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/product_model.dart';

class ProductStreamBuilder extends StatefulWidget {
  const ProductStreamBuilder({
    super.key,
    required this.service,
    required this.builder,
    this.loadingWidget,
    this.errorWidget,
  });

  final ProductFirestoreService service;
  final Widget Function(BuildContext context, List<Product> products) builder;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  @override
  State<ProductStreamBuilder> createState() => _ProductStreamBuilderState();
}

class _ProductStreamBuilderState extends State<ProductStreamBuilder> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> _productsStream;

  @override
  void initState() {
    super.initState();
    _productsStream = widget.service.getProducts();
  }

  @override
  void didUpdateWidget(covariant ProductStreamBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      _productsStream = widget.service.getProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _productsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return widget.loadingWidget ??
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              );
        }
        if (snapshot.hasError) {
          return widget.errorWidget ??
              const EmptyView(
                icon: Icons.error_outline,
                message: 'Terjadi kesalahan saat memuat data produk.',
              );
        }

        final docs = snapshot.data?.docs ?? const [];
        final products = docs
            .map((doc) => Product.fromMap(doc.data(), id: doc.id))
            .toList();
        return widget.builder(context, products);
      },
    );
  }
}
