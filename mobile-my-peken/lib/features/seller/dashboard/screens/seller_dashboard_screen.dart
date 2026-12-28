import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../products/widgets/product_stream_builder.dart';
import '../../kyc/screens/kyc_registration_screen.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  Widget _buildMetricsGrid(AppControllers app, String activeProductsCount) {
    final metrics = [
      (title: 'Pesan Baru', count: '${app.chat.threads.length}', tab: 3),
      (title: 'Siap Dikirim', count: '1', tab: null),
      (title: 'Komplain Pesanan', count: '0', tab: null),
      (title: 'Produk Aktif', count: activeProductsCount, tab: 1),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (ctx, i) {
        final m = metrics[i];
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: m.tab != null ? () => onSwitchTab(m.tab!) : null,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  m.title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.gray),
                ),
                Text(
                  m.count,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.brand),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        AppCard(
          child: Row(
            children: [
              ProductThumb(
                path: 'assets/images/Sakamoto.jpg',
                memoryBytes: app.kyc.submission?.logoImage?.bytes,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${app.kyc.storeName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Ini ringkasan terbaru toko kamu hari ini',
                      style: TextStyle(fontSize: 12, color: AppColors.gray),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Saldo Toko: ${formatRupiah(app.wallet.sellerBalance)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('Penting Hari Ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ProductStreamBuilder(
          service: app.productService,
          loadingWidget: _buildMetricsGrid(app, '...'),
          errorWidget: _buildMetricsGrid(app, '-'),
          builder: (context, products) {
            final activeProducts = products.where((p) => !p.isHidden).length;
            return _buildMetricsGrid(app, '$activeProducts');
          },
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined, color: AppColors.brand),
                title: const Text('Kelola Etalase & Produk'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onSwitchTab(1),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.brand),
                title: const Text('Dompet & Keuangan Toko'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onSwitchTab(2),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.verified_user_outlined, color: AppColors.brand),
                title: const Text('Profil & Status KYC Toko'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const KycRegistrationScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
