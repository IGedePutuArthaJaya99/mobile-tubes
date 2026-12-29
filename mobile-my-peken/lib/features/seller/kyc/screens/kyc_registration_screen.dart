import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/image_upload_box.dart';
import '../data/kyc_options.dart';
import '../models/kyc_submission.dart';
import 'kyc_verification_screen.dart';

class KycRegistrationScreen extends StatefulWidget {
  const KycRegistrationScreen({
    super.key,
    this.onGoSellerDashboard,
    this.onGoShopping,
  });

  final VoidCallback? onGoSellerDashboard;
  final VoidCallback? onGoShopping;

  @override
  State<KycRegistrationScreen> createState() => _KycRegistrationScreenState();
}

class _KycRegistrationScreenState extends State<KycRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaToko = TextEditingController();
  final _telepon = TextEditingController();
  final _deskripsi = TextEditingController();
  final _nik = TextEditingController();
  final _rekening = TextEditingController();
  final _pemilik = TextEditingController();
  final _provinsi = TextEditingController(text: 'Provinsi Bali');
  final _alamat = TextEditingController();

  String _bank = kBanks.first;
  String _kabupaten = kKabupatenSarbagita.first;
  PickedImageData? _logoImage;
  PickedImageData? _ktpImage;
  PickedImageData? _selfieImage;
  bool _submitted = false;
  bool _submitting = false;
  bool _loadedDraft = false;
  bool _editingRejected = false;

// isi otomatis kotak yg di tolak admin sblmnya
  void _hydrateFrom(KycSubmission k) {
    _loadedDraft = true;
    _namaToko.text = k.namaToko;
    _telepon.text = k.nomorTelepon;
    _deskripsi.text = k.deskripsiToko;
    _nik.text = k.nik;
    _rekening.text = k.nomorRekening;
    _pemilik.text = k.namaPemilik;
    _alamat.text = k.alamatLengkap;
    if (kBanks.contains(k.bank)) _bank = k.bank;
    if (kKabupatenSarbagita.contains(k.kabupaten)) _kabupaten = k.kabupaten;
    _logoImage = k.logoImage;
    _ktpImage = k.ktpImage;
    _selfieImage = k.selfieImage;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedDraft) return;
    final k = AppScope.of(context).kyc.submission;
    if (k == null) return;
    _hydrateFrom(k);
  }

  @override
  void dispose() {
    for (final c in [_namaToko, _telepon, _deskripsi, _nik, _rekening, _pemilik, _provinsi, _alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, [String? Function(String text)? check]) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return 'Belum diisi.';
    return check?.call(text);
  }

// reset tombol
  void _reset() {
    for (final c in [_namaToko, _telepon, _deskripsi, _nik, _rekening, _pemilik, _alamat]) {
      c.clear();
    }
    setState(() {
      _bank = kBanks.first;
      _kabupaten = kKabupatenSarbagita.first;
      _logoImage = null;
      _ktpImage = null;
      _selfieImage = null;
      _submitted = false;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitted = true);
    final formOk = _formKey.currentState!.validate();
    final photosOk = _logoImage != null && _ktpImage != null && _selfieImage != null;
    if (!formOk || !photosOk) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Periksa kembali kolom yang belum diisi dan pastikan semua foto sudah diunggah.'),
            backgroundColor: AppColors.highlight,
          ),
        );
      return;
    }

    final app = AppScope.of(context);
    if (!app.auth.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Sesi akun berakhir. Silakan masuk kembali.'),
            backgroundColor: AppColors.highlight,
          ),
        );
      return;
    }
    if (app.auth.isSeller) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Akun ini sudah memiliki toko aktif.'),
            backgroundColor: AppColors.highlight,
          ),
        );
      return;
    }
    setState(() => _submitting = true);
    final err = await app.kyc.submitAsync(
      KycSubmission(
        userId: app.auth.userId,
        ownerUsername: app.auth.userName,
        namaToko: _namaToko.text.trim(),
        nomorTelepon: _telepon.text.trim(),
        deskripsiToko: _deskripsi.text.trim(),
        nik: _nik.text.trim(),
        bank: _bank,
        nomorRekening: _rekening.text.trim(),
        namaPemilik: _pemilik.text.trim(),
        kabupaten: _kabupaten,
        alamatLengkap: _alamat.text.trim(),
        logoImage: _logoImage,
        ktpImage: _ktpImage,
        selfieImage: _selfieImage,
        createdAt: formatTodayDate(),
      ),
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (err == null) _editingRejected = false;
    });
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(err), backgroundColor: AppColors.highlight));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final kyc = app.kyc.submission;
    final showStatus = app.auth.isSeller ||
        (kyc != null && kyc.isSubmitted && !(kyc.isRejected && _editingRejected));
    if (showStatus) {
      return KycVerificationScreen(
        onGoSellerDashboard: widget.onGoSellerDashboard,
        onGoShopping: widget.onGoShopping,
        onEditRejected: (rejected) {
          _hydrateFrom(rejected);
          setState(() {
            _editingRejected = true;
            _submitted = false;
          });
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran & KYC Toko')),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            if (kyc != null && kyc.rejectionReason.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.highlight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.highlight.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Catatan Penolakan Admin: ${kyc.rejectionReason}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.highlight,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Profil Toko', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nama Toko *',
                    controller: _namaToko,
                    hint: 'Masukkan nama toko',
                    validator: (v) => _required(v, (t) => t.length < 3 ? 'Minimal 3 karakter.' : null),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nomor Telepon Toko *',
                    controller: _telepon,
                    hint: '081234567890',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    validator: (v) => _required(
                      v,
                      (t) => !isValidIndoPhone(t) ? 'Wajib awalan 08 dan 10-13 digit angka.' : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Deskripsi Singkat Toko *',
                    controller: _deskripsi,
                    maxLines: 3,
                    validator: (v) => _required(v, (t) => t.length < 10 ? 'Minimal 10 karakter.' : null),
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Foto / Logo Toko *',
                    hint: 'Unggah Logo Toko',
                    image: _logoImage,
                    errorText: _submitted && _logoImage == null ? 'Logo toko belum diisi.' : null,
                    onPicked: (img) => setState(() => _logoImage = img),
                    onRemoved: () => setState(() => _logoImage = null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Identitas & Rekening', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'NIK (16 Digit KTP) *',
                    controller: _nik,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    validator: (v) => _required(
                      v,
                      (t) => onlyDigits(t).length != 16 ? 'NIK wajib 16 digit.' : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Foto KTP Asli *',
                    hint: 'Scan / Foto KTP',
                    image: _ktpImage,
                    showKtpFrame: true,
                    errorText: _submitted && _ktpImage == null ? 'Foto KTP belum diisi.' : null,
                    onPicked: (img) => setState(() => _ktpImage = img),
                    onRemoved: () => setState(() => _ktpImage = null),
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Selfie dengan KTP *',
                    hint: 'Wajah & KTP terlihat jelas',
                    image: _selfieImage,
                    preferFrontCamera: true,
                    errorText: _submitted && _selfieImage == null ? 'Selfie dengan KTP belum diisi.' : null,
                    onPicked: (img) => setState(() => _selfieImage = img),
                    onRemoved: () => setState(() => _selfieImage = null),
                  ),
                  const SizedBox(height: 10),
                  LabeledDropdown<String>(
                    label: 'Bank Pencairan *',
                    value: _bank,
                    items: kBanks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                    onChanged: (v) => setState(() => _bank = v),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nomor Rekening *',
                    controller: _rekening,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(20),
                    ],
                    validator: (v) => _required(v, (t) {
                      final n = onlyDigits(t).length;
                      return (n < 8 || n > 20) ? 'Nomor rekening 8-20 digit.' : null;
                    }),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nama Pemilik Rekening *',
                    controller: _pemilik,
                    validator: (v) => _required(v, (t) => t.length < 3 ? 'Minimal 3 karakter.' : null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lokasi Toko (Sarbagita)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  LabeledField(label: 'Provinsi', controller: _provinsi, readOnly: true),
                  const SizedBox(height: 10),
                  LabeledDropdown<String>(
                    label: 'Kabupaten / Kota *',
                    value: _kabupaten,
                    items: kKabupatenSarbagita.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                    onChanged: (v) => setState(() => _kabupaten = v),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Alamat Lengkap *',
                    controller: _alamat,
                    maxLines: 2,
                    validator: (v) => _required(v, (t) => t.length < 10 ? 'Minimal 10 karakter.' : null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: _reset, child: const Text('Reset'))),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.kycGreen),
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.pureWhite),
                          )
                        : const Text('Kirim Pengajuan'),
                  ),
                ),
              ],
            ),
          ],
          ),
        ),
      ),
    );
  }
}
