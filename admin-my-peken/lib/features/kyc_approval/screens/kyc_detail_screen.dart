import 'package:flutter/material.dart';
import '../../../app/admin_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/kyc_request.dart';
import '../widgets/doc_preview_card.dart';
import '../widgets/reject_kyc_dialog.dart';

class KycDetailScreen extends StatefulWidget {
  const KycDetailScreen({super.key, required this.kycId});

  final String kycId;

  @override
  State<KycDetailScreen> createState() => _KycDetailScreenState();
}

class _KycDetailScreenState extends State<KycDetailScreen> {
  bool _busy = false;

  Future<void> _handleReject(KycRequest req) async {
    if (_busy) return;
    final reason = await showRejectKycDialog(context, req.namaToko);
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await AdminScope.of(context).rejectKyc(req.id, reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(

        // notif ketika tombol tolak di klik
            content: Text('Pengajuan "${req.namaToko}" ditolak.'),
            backgroundColor: AppColors.highlight,
          ),
        );


    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menolak pengajuan. Periksa koneksi internet.'),
          backgroundColor: AppColors.highlight,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleApprove(KycRequest req) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AdminScope.of(context).approveKyc(req.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(

  // notif ketika tombol setuju di klik
          SnackBar(
            content: Text('Toko "${req.namaToko}" disetujui & akun naik menjadi Pembeli & Penjual.'),
            backgroundColor: AppColors.brand,
          ),
        );



    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.highlight),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menyetujui toko. Periksa koneksi internet.'),
            backgroundColor: AppColors.highlight,
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminScope.of(context);
    final idx = state.kycList.indexWhere((k) => k.id == widget.kycId);
    if (idx < 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail KYC Toko')),
        body: const EmptyView(icon: Icons.storefront_outlined, message: 'Data KYC tidak ditemukan.'),
      );
    }
    final req = state.kycList[idx];
    final isPending = req.status == KycStatus.pending;

  // APPBAR
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Profil & KYC')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(

              // Nama toko
                          req.namaToko,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),

              // Status Disetujui. Ditolak, Menunggu
                      StatusBadge(status: req.status.name),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(

              // Username, kabupaten, provinsi
                    '@${req.ownerUsername} · ${req.kabupaten}, ${req.provinsi}',
                    style: const TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                  if (req.status == KycStatus.rejected && req.rejectionReason.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.highlight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.highlight.withValues(alpha: 0.35)),
                      ),
                      child: Text(


                // Alasan Penolakan
                        'Alasan Penolakan: ${req.rejectionReason}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.highlight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),


            // CARD Profil dan lokasi Toko
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Profil & Lokasi Toko', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  InfoRow(label: 'No. Telepon', value: req.nomorTelepon),
                  InfoRow(label: 'Wilayah', value: '${req.kabupaten}, ${req.provinsi}'),
                  InfoRow(label: 'Alamat', value: req.alamatLengkap),
                  InfoRow(label: 'Deskripsi', value: req.deskripsiToko),
                  InfoRow(label: 'Tanggal Daftar', value: req.createdAt),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(

            
            // CARD Identitas KTP & Rekening
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Identitas KTP & Rekening', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  InfoRow(label: 'NIK (16 Digit)', value: req.nik),
                  InfoRow(label: 'Bank Pencairan', value: req.bank),
                  InfoRow(label: 'No. Rekening', value: req.nomorRekening),
                  InfoRow(label: 'Nama Rekening', value: req.namaPemilik),
                ],
              ),
            ),



            //  CARD Dokumen Verifikasi (KYC)
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dokumen Verifikasi (KYC)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DocPreviewCard(
                          label: 'Logo Toko',
                          bytes: req.decodeImage(req.logoBase64),
                          icon: Icons.storefront_outlined,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DocPreviewCard(
                          label: 'Foto KTP',
                          bytes: req.decodeImage(req.ktpBase64),
                          icon: Icons.badge_outlined,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DocPreviewCard(
                          label: 'Selfie KTP',
                          bytes: req.decodeImage(req.selfieBase64),
                          icon: Icons.face_outlined,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),


          // IF MENUNGGU KYC
            if (isPending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.highlight,
                        side: const BorderSide(color: AppColors.highlight),
                      ),
                      onPressed: _busy ? null : () => _handleReject(req),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.kycGreen),
                      onPressed: _busy ? null : () => _handleApprove(req),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.pureWhite,
                              ),
                            )
                          : const Text('Setujui Toko'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
