import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/common_widgets.dart';
import '../features/auth/screens/auth_screen.dart';
import '../features/seller/kyc/models/kyc_submission.dart';
import '../features/seller/kyc/screens/kyc_registration_screen.dart';
import 'app_scope.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({
    super.key,
    required this.onOpenSeller,
    required this.onGoShopping,
  });

  final VoidCallback onOpenSeller;
  final VoidCallback onGoShopping;

  String _kycMenuTitle(KycSubmission? kyc) => switch (kyc?.status) {
    KycStatus.pending => 'KYC Toko (Menunggu Admin)',
    KycStatus.approved => 'Status KYC Toko (Aktif)',
    _ => 'Buka Toko Gratis (KYC)',
  };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final auth = app.auth;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        AppCard(
          child: Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.brand,
                child: Icon(Icons.person, color: AppColors.pureWhite, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.isLoggedIn ? auth.userName : 'Tamu MyPeken',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      auth.isLoggedIn
                          ? (auth.userIdentifier.isNotEmpty
                              ? auth.userIdentifier
                              : 'Akun Pembeli Aktif')
                          : 'Masuk untuk mulai berbelanja & membuka toko',
                      style: const TextStyle(fontSize: 12, color: AppColors.gray),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!auth.isLoggedIn) ...[
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                  ),
                  child: const Text('Masuk'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen(initialRegister: true)),
                  ),
                  child: const Text('Daftar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.brand),
                title: const Text('Saldo Refund'),
                trailing: Text(
                  formatRupiah(app.wallet.buyerBalance),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.brand),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.storefront_outlined, color: AppColors.brand),
                title: Text(_kycMenuTitle(app.kyc.submission)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KycRegistrationScreen(
                      onGoSellerDashboard: onOpenSeller,
                      onGoShopping: onGoShopping,
                    ),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: AppColors.cta),
                title: const Text('Beralih ke Dashboard Penjual'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenSeller,
              ),
              if (auth.isLoggedIn) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.highlight),
                  title: const Text('Keluar Akun', style: TextStyle(color: AppColors.highlight)),
                  onTap: auth.logout,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
