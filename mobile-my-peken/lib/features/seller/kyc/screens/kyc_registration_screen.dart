import 'package:flutter/material.dart';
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
  bool _showUploadErrors = false;
  bool _loadedDraft = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedDraft) return;
    _loadedDraft = true;
    final k = AppScope.of(context).kyc.submission;
    if (k == null) return;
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
  void dispose() {
    for (final c in [_namaToko, _telepon, _deskripsi, _nik, _rekening, _pemilik, _provinsi, _alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() {
    _formKey.currentState?.reset();
    for (final c in [_namaToko, _telepon, _deskripsi, _nik, _rekening, _pemilik, _alamat]) {
      c.clear();
    }
    setState(() {
      _bank = kBanks.first;
      _kabupaten = kKabupatenSarbagita.first;
      _logoImage = null;
      _ktpImage = null;
      _selfieImage = null;
      _showUploadErrors = false;
    });
    AppScope.of(context).kyc.reset();
  }

  void _submit() {
    final formOk = _formKey.currentState!.validate();
    final photosOk = _logoImage != null && _ktpImage != null && _selfieImage != null;
    if (!formOk || !photosOk) {
      setState(() => _showUploadErrors = !photosOk);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periksa kembali kolom wajib dan pastikan semua foto sudah diunggah.'),
          backgroundColor: AppColors.highlight,
        ),
      );
      return;
    }

    AppScope.of(context).kyc.submit(
      KycSubmission(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kyc = AppScope.of(context).kyc.submission;
    if (kyc != null && kyc.isSubmitted) {
      return KycVerificationScreen(
        onGoSellerDashboard: widget.onGoSellerDashboard,
        onGoShopping: widget.onGoShopping,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran & KYC Toko')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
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
                    validator: (v) => (v == null || v.trim().length < 3) ? 'Minimal 3 karakter.' : null,
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nomor Telepon Toko *',
                    controller: _telepon,
                    hint: '081234567890',
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || !isValidIndoPhone(v)) ? 'Nomor HP tidak valid.' : null,
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Deskripsi Singkat Toko *',
                    controller: _deskripsi,
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().length < 10) ? 'Minimal 10 karakter.' : null,
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Foto / Logo Toko *',
                    hint: 'Unggah Logo Toko',
                    image: _logoImage,
                    errorText: _showUploadErrors && _logoImage == null ? 'Logo toko wajib diunggah.' : null,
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
                    validator: (v) => onlyDigits(v ?? '').length != 16 ? 'NIK wajib 16 digit.' : null,
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Foto KTP Asli *',
                    hint: 'Scan / Foto KTP',
                    image: _ktpImage,
                    errorText: _showUploadErrors && _ktpImage == null ? 'Foto KTP wajib diunggah.' : null,
                    onPicked: (img) => setState(() => _ktpImage = img),
                    onRemoved: () => setState(() => _ktpImage = null),
                  ),
                  const SizedBox(height: 10),
                  ImageUploadBox(
                    label: 'Selfie dengan KTP *',
                    hint: 'Wajah & KTP terlihat jelas',
                    image: _selfieImage,
                    errorText: _showUploadErrors && _selfieImage == null ? 'Selfie dengan KTP wajib diunggah.' : null,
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
                    validator: (v) {
                      final n = onlyDigits(v ?? '').length;
                      return (n < 8 || n > 20) ? 'Nomor rekening 8-20 digit.' : null;
                    },
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Nama Pemilik Rekening *',
                    controller: _pemilik,
                    validator: (v) => (v == null || v.trim().length < 3) ? 'Minimal 3 karakter.' : null,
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
                    validator: (v) => (v == null || v.trim().length < 10) ? 'Minimal 10 karakter.' : null,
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
                    onPressed: _submit,
                    child: const Text('Kirim Pengajuan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
