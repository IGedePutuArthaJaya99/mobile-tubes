import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/services/kyc_firestore_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../models/kyc_submission.dart';

class KycVerificationScreen extends StatefulWidget {
  const KycVerificationScreen({
    super.key,
    this.onGoSellerDashboard,
    this.onGoShopping,
    this.onEditRejected,
  });

  final VoidCallback? onGoSellerDashboard;
  final VoidCallback? onGoShopping;
  final ValueChanged<KycSubmission>? onEditRejected;

  @override
  State<KycVerificationScreen> createState() => _KycVerificationScreenState();
}

class _KycVerificationScreenState extends State<KycVerificationScreen> {
  final _service = KycFirestoreService();
  Stream<KycSubmission?>? _kycStream;
  String _streamUid = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = AppScope.of(context).auth.userId;
    if (_service.isReady && uid.isNotEmpty && uid != _streamUid) {
      _streamUid = uid;
      _kycStream = _service.watchKyc(uid);
    } else if (!_service.isReady || uid.isEmpty) {
      _streamUid = '';
      _kycStream = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (_kycStream == null) {
      return _buildScaffold(context, app, app.kyc.submission);
    }

    return StreamBuilder<KycSubmission?>(
      stream: _kycStream,
      initialData: app.kyc.submission,
      builder: (context, snapshot) {
        final kyc = snapshot.connectionState == ConnectionState.waiting
            ? app.kyc.submission
            : snapshot.data;
        return _buildScaffold(context, app, kyc);
      },
    );
  }

  void _openSellerDashboard(BuildContext context, AppControllers app) {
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
    app.auth.promoteToSeller();
    app.auth.setSellerMode(true);
    Navigator.pop(context);
    widget.onGoSellerDashboard?.call();
  }

  Widget _buildScaffold(BuildContext context, AppControllers app, KycSubmission? kyc) {
    if (kyc == null && app.auth.isSeller) {
      return Scaffold(
        appBar: AppBar(title: const Text('Status Verifikasi KYC')),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFE6F4EA),
                    child: Icon(Icons.verified, size: 32, color: AppColors.kycGreen),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Toko Kamu Sudah Aktif',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Setiap akun hanya dapat mendaftarkan satu toko di MyPeken.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cta,
                        foregroundColor: AppColors.black,
                      ),
                      onPressed: () => _openSellerDashboard(context, app),
                      child: const Text('Buka Dashboard Seller'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.kycGreen),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onGoShopping?.call();
                      },
                      child: const Text('Lanjut Belanja'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (kyc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Status Verifikasi KYC')),
        body: const EmptyView(
          icon: Icons.verified_user_outlined,
          message: 'Belum ada pengajuan KYC toko.',
        ),
      );
    }

    final approved = kyc.isApproved;
    final rejected = kyc.isRejected;

    final (iconBg, iconColor, iconData, title, subtitle) = switch (kyc.status) {
      KycStatus.approved => (
        const Color(0xFFE6F4EA),
        AppColors.kycGreen,
        Icons.verified,
        'Pengajuan Toko Disetujui & Aktif',
        'Halo ${kyc.namaPemilik}, toko ${kyc.namaToko} telah diverifikasi dan aktif di MyPeken.',
      ),
      KycStatus.rejected => (
        AppColors.highlight.withValues(alpha: 0.14),
        AppColors.highlight,
        Icons.cancel_outlined,
        'Pengajuan Toko Ditolak',
        'Halo ${kyc.namaPemilik}, pengajuan toko ${kyc.namaToko} perlu diperbaiki sebelum dapat diaktifkan.',
      ),
      _ => (
        AppColors.pendingBg,
        AppColors.pendingText,
        Icons.hourglass_top_rounded,
        'Menunggu Persetujuan Admin',
        'Halo ${kyc.namaPemilik}, data KYC toko ${kyc.namaToko} sedang diperiksa Tim Admin MyPeken (maks. 1×24 jam kerja).',
      ),
    };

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
                  backgroundColor: iconBg,
                  child: Icon(iconData, size: 32, color: iconColor),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray),
                ),
                const SizedBox(height: 18),
                _KycStepper(status: kyc.status),
                const SizedBox(height: 16),
                if (rejected) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.highlight.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.highlight.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alasan Penolakan Admin',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.highlight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          kyc.rejectionReason.isNotEmpty
                              ? kyc.rejectionReason
                              : 'Dokumen KTP atau data rekening belum sesuai.',
                          style: const TextStyle(fontSize: 12, color: AppColors.black),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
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
                            errorBuilder: (_, _, _) => Container(
                              width: 48,
                              height: 48,
                              color: AppColors.lightGray.withValues(alpha: 0.4),
                              alignment: Alignment.center,
                              child: const Icon(Icons.storefront_outlined, size: 22),
                            ),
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
                        : 'Sambil menunggu atau memperbaiki pengajuan, akun Anda tetap dapat digunakan untuk berbelanja di MyPeken.',
                    style: const TextStyle(fontSize: 12, color: AppColors.infoText),
                  ),
                ),
                const SizedBox(height: 16),
                if (approved) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cta,
                        foregroundColor: AppColors.black,
                      ),
                      onPressed: () => _openSellerDashboard(context, app),
                      child: const Text('Buka Dashboard Seller'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ] else if (rejected) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.highlight),
                      onPressed: () {
                        if (widget.onEditRejected != null) {
                          widget.onEditRejected!(kyc);
                        } else {
                          app.kyc.reopenForm();
                        }
                      },
                      child: const Text('Perbaiki & Ajukan Ulang'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.kycGreen),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onGoShopping?.call();
                    },
                    child: const Text('Lanjut Belanja'),
                  ),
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
  const _KycStepper({required this.status});

  final KycStatus status;

  @override
  Widget build(BuildContext context) {
    final approved = status == KycStatus.approved;
    final rejected = status == KycStatus.rejected;

    final steps = [
      (label: 'Data Dikirim', done: true, active: false, failed: false),
      (label: 'Verifikasi Admin', done: approved, active: !approved && !rejected, failed: rejected),
      (label: 'Toko Aktif', done: approved, active: false, failed: false),
    ];

    return Row(
      children: steps.map((s) {
        final bg = s.failed
            ? AppColors.highlight
            : s.done
                ? AppColors.kycGreen
                : (s.active ? AppColors.pendingBg : AppColors.lightGray);
        final fg = (s.done || s.failed)
            ? AppColors.pureWhite
            : (s.active ? AppColors.pendingText : AppColors.gray);
        final icon = s.failed
            ? Icons.close
            : s.done
                ? Icons.check
                : (s.active ? Icons.schedule : Icons.circle_outlined);
        final textColor = s.failed
            ? AppColors.highlight
            : s.done
                ? AppColors.kycGreen
                : (s.active ? AppColors.pendingText : AppColors.gray);

        return Expanded(
          child: Column(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: bg,
                child: Icon(icon, size: 16, color: fg),
              ),
              const SizedBox(height: 5),
              Text(
                s.label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
