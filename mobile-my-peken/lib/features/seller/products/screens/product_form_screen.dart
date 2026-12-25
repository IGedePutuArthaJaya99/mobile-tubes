import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/image_upload_box.dart';
import '../../../products/data/product_seed.dart';
import '../../../products/models/product_model.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title ?? '');
  late final _desc = TextEditingController(text: widget.product?.description ?? '');
  late final _price = TextEditingController(text: widget.product?.price.toString() ?? '');
  late final _stock = TextEditingController(text: (widget.product?.stock ?? 10).toString());
  late final _brand = TextEditingController(text: widget.product?.brand ?? 'Peken Bali');
  late final _sku = TextEditingController(text: widget.product?.sku ?? '');
  late final _weight = TextEditingController(text: (widget.product?.weightGram ?? 250).toString());
  late String _category = widget.product?.category ?? 'groceries';
  late bool _isHidden = widget.product?.isHidden ?? false;
  PickedImageData? _pickedPhoto;
  bool _removedPhoto = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final existingBytes = widget.product?.thumbnailBytes;
    if (existingBytes != null) {
      _pickedPhoto = PickedImageData(bytes: existingBytes, fileName: 'foto-produk.jpg');
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _desc, _price, _stock, _brand, _sku, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final app = AppScope.of(context);
    final price = int.tryParse(onlyDigits(_price.text)) ?? 0;
    final stock = (int.tryParse(onlyDigits(_stock.text)) ?? 1).clamp(0, 99999);
    final weight = (int.tryParse(onlyDigits(_weight.text)) ?? 250).clamp(1, 99999);

    if (_isEdit) {
      app.products.update(
        widget.product!.copyWith(
          title: _title.text.trim(),
          description: _desc.text.trim(),
          category: _category,
          price: price,
          stock: stock,
          brand: _brand.text.trim(),
          sku: _sku.text.trim(),
          weightGram: weight,
          thumbnailBytes: _pickedPhoto?.bytes,
          clearThumbnailBytes: _removedPhoto && _pickedPhoto == null,
          isHidden: _isHidden,
        ),
      );
    } else {
      app.products.add(
        Product(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _title.text.trim(),
          description: _desc.text.trim(),
          category: _category,
          price: price,
          stock: stock,
          brand: _brand.text.trim(),
          sku: _sku.text.trim().isEmpty ? 'MPK-NEW' : _sku.text.trim(),
          weightGram: weight,
          thumbnailBytes: _pickedPhoto?.bytes,
          storeName: app.kyc.storeName,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final categories = kProductCategories.where((c) => c.slug != 'all').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus Produk',
              onPressed: () {
                app.products.delete(widget.product!.id);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.delete_outline, color: AppColors.highlight),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ImageUploadBox(
                    label: 'Foto Produk',
                    hint: 'Unggah Foto Produk (Opsional)',
                    image: _pickedPhoto,
                    onPicked: (img) => setState(() {
                      _pickedPhoto = img;
                      _removedPhoto = false;
                    }),
                    onRemoved: () => setState(() {
                      _pickedPhoto = null;
                      _removedPhoto = true;
                    }),
                  ),
                  const SizedBox(height: 12),
                  LabeledField(
                    label: 'Nama Produk *',
                    controller: _title,
                    hint: 'Contoh: Kopi Arabika Kintamani 250g',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama produk wajib diisi.' : null,
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Deskripsi *',
                    controller: _desc,
                    hint: 'Tulis deskripsi produk...',
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Deskripsi wajib diisi.' : null,
                  ),
                  const SizedBox(height: 10),
                  LabeledDropdown<String>(
                    label: 'Kategori',
                    value: categories.any((c) => c.slug == _category) ? _category : 'groceries',
                    items: categories.map((c) => DropdownMenuItem(value: c.slug, child: Text(c.label))).toList(),
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: 'Harga (Rp) *',
                          controller: _price,
                          keyboardType: TextInputType.number,
                          validator: (v) => (int.tryParse(onlyDigits(v ?? '')) ?? 0) <= 0
                              ? 'Isi harga valid.'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: 'Stok *',
                          controller: _stock,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: LabeledField(label: 'Brand', controller: _brand)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: 'Berat (gram)',
                          controller: _weight,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LabeledField(label: 'SKU', controller: _sku, hint: 'MPK-001'),
                  if (_isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.cta,
                      title: const Text(
                        'Sembunyikan dari Etalase Pembeli',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: _isHidden,
                      onChanged: (v) => setState(() => _isHidden = v),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
