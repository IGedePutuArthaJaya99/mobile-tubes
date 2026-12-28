import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/auth_errors.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/common_widgets.dart';
import '../features/auth/screens/auth_screen.dart';
import '../features/buyer/address/screens/address_list_screen.dart';
import '../features/local_data/screens/local_items_screen.dart';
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

  String _kycMenuTitle(AppControllers app) {
    if (app.auth.isSeller) return 'Status KYC Toko (Aktif)';
    return switch (app.kyc.submission?.status) {
      KycStatus.pending => 'KYC Toko (Menunggu Admin)',
      KycStatus.approved => 'Status KYC Toko (Aktif)',
      KycStatus.rejected => 'KYC Toko (Ditolak - Perbaiki)',
      _ => 'Buka Toko Gratis (KYC)',
    };
  }

  void _openAddresses(BuildContext context, AppControllers app) {
    if (!app.auth.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Silakan masuk atau daftar terlebih dahulu untuk mengelola alamat.'),
            backgroundColor: AppColors.brand,
          ),
        );
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddressListScreen()),
    );
  }

  void _openKyc(BuildContext context, AppControllers app) {
    if (!app.auth.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Silakan masuk atau daftar terlebih dahulu untuk membuka toko.'),
            backgroundColor: AppColors.brand,
          ),
        );
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KycRegistrationScreen(
          onGoSellerDashboard: onOpenSeller,
          onGoShopping: onGoShopping,
        ),
      ),
    );
  }

  void _openSeller(BuildContext context, AppControllers app) {
    if (!app.auth.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Silakan masuk terlebih dahulu untuk mengakses Dashboard Penjual.'),
            backgroundColor: AppColors.highlight,
          ),
        );
      return;
    }
    if (!app.auth.isSeller) {
      final msg = switch (app.kyc.submission?.status) {
        KycStatus.pending => 'Pengajuan toko kamu masih menunggu persetujuan Admin.',
        KycStatus.rejected => 'Pengajuan toko ditolak. Perbaiki data KYC terlebih dahulu.',
        _ => 'Akses ditolak. Daftar KYC toko dan tunggu persetujuan Admin terlebih dahulu.',
      };
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.highlight),
        );
      return;
    }
    if (app.auth.storeSuspended) {
      final dur = app.auth.storeSuspendUntil.isNotEmpty ? ' (${app.auth.storeSuspendUntil})' : '';
      final reason = app.auth.storeSuspendReason.isNotEmpty
          ? app.auth.storeSuspendReason
          : 'Hubungi Admin MyPeken.';
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('Toko kamu sedang disuspend$dur: $reason'),
            backgroundColor: AppColors.highlight,
          ),
        );
      return;
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    onOpenSeller();
  }

  void _openLocalItems(BuildContext context, AppControllers app) {
    if (!app.auth.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Silakan masuk terlebih dahulu untuk membuka Catatan Lokal.'),
            backgroundColor: AppColors.brand,
          ),
        );
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.push(context, MaterialPageRoute(builder: (_) => const LocalItemsScreen()));
  }

  void _showNotice(BuildContext context, String? error, String success) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(error ?? success),
          backgroundColor: error == null ? AppColors.brand : AppColors.highlight,
        ),
      );
  }

  Future<void> _linkGoogle(BuildContext context, AppControllers app) async {
    try {
      final err = await app.auth.linkGoogleAsync();
      if (!context.mounted) return;
      _showNotice(context, err, 'Akun Google berhasil ditautkan.');
    } catch (e) {
      if (!context.mounted) return;
      _showNotice(context, authErrorMessage(e), '');
    }
  }

  Future<void> _linkPassword(BuildContext context, AppControllers app) async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _LinkPasswordDialog(),
    );
    if (password == null || !context.mounted) return;
    try {
      final err = await app.auth.linkEmailPasswordAsync(
        email: app.auth.userEmail,
        password: password,
      );
      if (!context.mounted) return;
      _showNotice(context, err, 'Password berhasil ditambahkan. Kamu kini bisa masuk manual.');
    } catch (e) {
      if (!context.mounted) return;
      _showNotice(context, authErrorMessage(e), '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final auth = app.auth;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (!auth.isLoggedIn && auth.lastKickMessage.isNotEmpty) ...[
          _AlertBanner(message: auth.lastKickMessage),
          const SizedBox(height: 12),
        ],
        if (auth.isLoggedIn && auth.isSeller && auth.storeSuspended) ...[
          _AlertBanner(
            message:
                'Toko kamu sedang disuspend${auth.storeSuspendUntil.isNotEmpty ? ' (${auth.storeSuspendUntil})' : ''}: ${auth.storeSuspendReason.isNotEmpty ? auth.storeSuspendReason : 'Hubungi Admin MyPeken.'}',
          ),
          const SizedBox(height: 12),
        ],
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.brand,
                backgroundImage: auth.currentUser?.photoUrl.startsWith('http') == true
                    ? NetworkImage(auth.currentUser!.photoUrl)
                    : null,
                child: auth.currentUser?.photoUrl.startsWith('http') == true
                    ? null
                    : const Icon(Icons.person, color: AppColors.pureWhite, size: 28),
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
                          ? (auth.userPhone.isNotEmpty ? auth.userPhone : auth.userEmail)
                          : 'Masuk untuk mulai berbelanja & membuka toko',
                      style: const TextStyle(fontSize: 12, color: AppColors.gray),
                    ),
                    if (auth.isLoggedIn) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: auth.isSeller
                              ? AppColors.brand.withValues(alpha: 0.14)
                              : AppColors.cta.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          auth.roleLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: auth.isSeller ? AppColors.brand : AppColors.pendingText,
                          ),
                        ),
                      ),
                    ],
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
                leading: const Icon(Icons.location_on_outlined, color: AppColors.brand),
                title: const Text('Daftar Alamat'),
                subtitle: auth.isLoggedIn && app.address.activeAddress != null
                    ? Text(
                        app.address.activeAddress!.shortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.gray),
                      )
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openAddresses(context, app),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.storefront_outlined, color: AppColors.brand),
                title: Text(_kycMenuTitle(app)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openKyc(context, app),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: AppColors.cta),
                title: const Text('Beralih ke Dashboard Penjual'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openSeller(context, app),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.storage_outlined, color: AppColors.brand),
                title: const Text('Catatan Lokal (SQLite)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openLocalItems(context, app),
              ),
              if (auth.isLoggedIn && auth.currentUser != null) ...[
                const Divider(),
                if (auth.currentUser!.isGoogleAccount)
                  ListTile(
                    leading: const Icon(Icons.lock_outline, color: AppColors.brand),
                    title: const Text('Tambahkan Password (Login Manual)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _linkPassword(context, app),
                  )
                else
                  ListTile(
                    leading: const Icon(Icons.link, color: AppColors.brand),
                    title: const Text('Tautkan Akun Google'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _linkGoogle(context, app),
                  ),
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

class _LinkPasswordDialog extends StatefulWidget {
  const _LinkPasswordDialog();

  @override
  State<_LinkPasswordDialog> createState() => _LinkPasswordDialogState();
}

class _LinkPasswordDialogState extends State<_LinkPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tambahkan Password'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Password ini dipakai untuk masuk secara manual dengan email akun Google kamu.',
            style: TextStyle(fontSize: 12, color: AppColors.gray),
          ),
          const SizedBox(height: 12),
          LabeledField(
            label: 'Password Baru *',
            controller: _passwordCtrl,
            hint: 'Minimal 6 karakter',
            obscureText: _obscure,
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            validator: (v) => (v == null || v.length < 6)
                ? 'Password minimal 6 karakter.'
                : null,
          ),
          const SizedBox(height: 12),
          LabeledField(
            label: 'Ulangi Password *',
            controller: _confirmCtrl,
            hint: 'Ketik ulang password',
            obscureText: _obscure,
            validator: (v) => v != _passwordCtrl.text ? 'Password tidak sama.' : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      ElevatedButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, _passwordCtrl.text);
        },
        child: const Text('Simpan'),
      ),
    ],
  );
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.highlight.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.highlight.withValues(alpha: 0.4)),
    ),
    child: Text(
      message,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.highlight,
      ),
    ),
  );
}
