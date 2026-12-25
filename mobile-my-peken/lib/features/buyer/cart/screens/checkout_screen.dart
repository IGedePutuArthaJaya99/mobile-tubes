import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../data/checkout_options.dart';
import '../widgets/cart_item_tile.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _courierId = kCouriers.first.id;
  String _paymentId = kPayments.first.id;

  int get _shippingCost => kCouriers.firstWhere((c) => c.id == _courierId).cost;

  void _handlePay(AppControllers app, int grandTotal) {
    final courierLabel = kCouriers.firstWhere((c) => c.id == _courierId).label;
    final payLabel = kPayments.firstWhere((p) => p.id == _paymentId).label;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pesanan Dibuat'),
        content: Text(
          'Total tagihan ${formatRupiah(grandTotal)} melalui $payLabel ($courierLabel) berhasil dicatat.\n\nDana aman dalam rekening bersama MyPeken.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              app.cart.clear();
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (app.cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const EmptyView(
          icon: Icons.receipt_long_outlined,
          message: 'Belum ada produk untuk di-checkout.',
        ),
      );
    }

    final serviceFee = (app.cart.totalPrice * 0.01).round();
    final grandTotal = app.cart.totalPrice + _shippingCost + serviceFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: AppColors.brand),
                    SizedBox(width: 6),
                    Text(
                      'ALAMAT PENGIRIMAN',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.gray),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Rumah · ${app.auth.userName}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(
                  'Jl. Raya Puputan No. 14, ${app.auth.selectedLocation}',
                  style: const TextStyle(fontSize: 12, color: AppColors.gray),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...app.cart.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CartItemTile(item: item),
            ),
          ),
          const SizedBox(height: 4),
          AppCard(
            child: LabeledDropdown<String>(
              label: 'Pilih Kurir Pengiriman',
              value: _courierId,
              items: kCouriers
                  .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.label} (${formatRupiah(c.cost)})')))
                  .toList(),
              onChanged: (v) => setState(() => _courierId = v),
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: RadioGroup<String>(
              groupValue: _paymentId,
              onChanged: (v) {
                if (v != null) setState(() => _paymentId = v);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 6),
                  ...kPayments.map(
                    (p) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppColors.brand,
                      value: p.id,
                      title: Text(p.label, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                _SummaryRow('Subtotal Produk', formatRupiah(app.cart.totalPrice)),
                _SummaryRow('Ongkos Kirim', formatRupiah(_shippingCost)),
                _SummaryRow('Biaya Layanan (1%)', formatRupiah(serviceFee)),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
                _SummaryRow('Total Tagihan', formatRupiah(grandTotal), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _handlePay(app, grandTotal),
            child: const Text('Bayar Sekarang'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false});

  final String label, value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? AppColors.brand : AppColors.black,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
