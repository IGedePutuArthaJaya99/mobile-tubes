import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../models/kyc_submission.dart';

class KycVerificationScreen extends StatelessWidget {
  const KycVerificationScreen({
    super.key,
    this.onGoSellerDashboard,
    this.onGoShopping,
  });

  final VoidCallback? onGoSellerDashboard;
  final VoidCallback? onGoShopping;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final kyc = app.kyc.submission;

    if (kyc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Status Verifikasi KYC')),
        body: const EmptyView(
          icon: Icons.verified_user_outlined,
          message: 'Belum ada pengajuan KYC toko.',
        ),
      );
    }

    final approved = kyc.status == KycStatus.approved;

    return Scaffold(
      appBar: AppBar(title: const Text('Status Verifikasi KYC')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: approved ? const Color(0xFFE6F4EA) : AppColors.pendingBg,
                  child: Icon(
                    approved ? Icons.verified : Icons.hourglass_top_rounded,
                    size: 32,
                    color: approved ? AppColors.kycGreen : AppColors.pendingText,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  approved
                      ? 'Pengajuan Toko Disetujui & Aktif'
                      : 'Menunggu Persetujuan Admin',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  approved
                      ? 'Halo ${kyc.namaPemilik}, toko ${kyc.namaToko} telah diverifikasi dan aktif di MyPeken.'
                      : 'Halo ${kyc.namaPemilik}, data KYC toko ${kyc.namaToko} sedang diperiksa Tim Admin MyPeken (maks. 1×24 jam kerja).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray),
                ),
                const SizedBox(height: 18),
                _KycStepper(approved: approved),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.lightGray),
                  ),
                  child: Row(
                    children: [
                      if (kyc.logoImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            kyc.logoImage!.bytes,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          'Toko: ${kyc.namaToko}\nBank: ${kyc.bank}\nLokasi: ${kyc.kabupaten}, ${kyc.provinsi}',
                          style: const TextStyle(fontSize: 12, color: AppColors.black),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.infoBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    approved
                        ? 'Selamat! Anda dapat langsung membuka Dashboard Seller untuk mengelola etalase.'
                        : 'Sambil menunggu persetujuan Admin, akun Anda tetap dapat digunakan untuk berbelanja di MyPeken.',
                    style: const TextStyle(fontSize: 12, color: AppColors.infoText),
                  ),
                ),
                const SizedBox(height: 16),
                if (!approved) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cta,
                        foregroundColor: AppColors.black,
                      ),
                      onPressed: app.kyc.approveSimulation,
                      child: const Text('Simulasikan Persetujuan Admin'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cta,
                        foregroundColor: AppColors.black,
                      ),
                      onPressed: () {
                        app.auth.setSellerMode(true);
                        Navigator.pop(context);
                        onGoSellerDashboard?.call();
                      },
                      child: const Text('Buka Dashboard Seller'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: app.kyc.reopenForm,
                        child: const Text('Ubah Form'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.kycGreen),
                        onPressed: () {
                          Navigator.pop(context);
                          onGoShopping?.call();
                        },
                        child: const Text('Lanjut Belanja'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KycStepper extends StatelessWidget {
  const _KycStepper({required this.approved});

  final bool approved;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (label: 'Data Dikirim', done: true, active: false),
      (label: 'Verifikasi Admin', done: approved, active: !approved),
      (label: 'Toko Aktif', done: approved, active: false),
    ];

    return Row(
      children: steps.map((s) {
        final bg = s.done
            ? AppColors.kycGreen
            : (s.active ? AppColors.pendingBg : AppColors.lightGray);
        final fg = s.done
            ? AppColors.pureWhite
            : (s.active ? AppColors.pendingText : AppColors.gray);
        return Expanded(
          child: Column(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: bg,
                child: Icon(
                  s.done ? Icons.check : (s.active ? Icons.schedule : Icons.circle_outlined),
                  size: 16,
                  color: fg,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                s.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: s.done
                      ? AppColors.kycGreen
                      : (s.active ? AppColors.pendingText : AppColors.gray),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
