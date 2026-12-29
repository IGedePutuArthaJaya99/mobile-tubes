import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../models/user_address.dart';
import '../widgets/address_card.dart';
import 'address_map_picker_screen.dart';

const _kLabelSuggestions = ['Rumah', 'Kantor', 'Apartemen', 'Kos'];

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.address});

  final UserAddress? address;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  final _recipientCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _fullAddressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isPrimary = false;
  bool _initialized = false;
  bool _submitted = false;
  bool _saving = false;

  bool get _isEdit => widget.address != null;
  bool get _hasPinpoint => _latitude != null && _longitude != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final existing = widget.address;
    if (existing != null) {
      _labelCtrl.text = existing.label;
      _recipientCtrl.text = existing.recipientName;
      _phoneCtrl.text = existing.phone;
      _fullAddressCtrl.text = existing.fullAddress;
      _noteCtrl.text = existing.note;
      _latitude = existing.latitude;
      _longitude = existing.longitude;
      _isPrimary = existing.isPrimary;
      return;
    }
    final app = AppScope.of(context);
    if (app.auth.isLoggedIn) {
      _recipientCtrl.text = app.auth.userName;
      _phoneCtrl.text = app.auth.userPhone;
    }
    if (!app.address.hasAddresses) {
      _isPrimary = true;
    }
  }

  @override
  void dispose() {
    for (final c in [_labelCtrl, _recipientCtrl, _phoneCtrl, _fullAddressCtrl, _noteCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _showSnack(String message, {Color color = AppColors.highlight}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  Future<void> _openMapPicker(AppControllers app) async {
    final initialPoint = _hasPinpoint ? LatLng(_latitude!, _longitude!) : null;
    final picked = await Navigator.push<PickedLocation>(
      context,
      MaterialPageRoute(
        builder: (_) => AddressMapPickerScreen(
          initialPoint: initialPoint,
          savedAddresses: app.address.addresses,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _latitude = picked.latitude;
      _longitude = picked.longitude;
      if (picked.address.isNotEmpty) {
        _fullAddressCtrl.text = picked.address;
      }
    });
  }

  Future<void> _handleDelete(AppControllers app) async {
    final target = widget.address;
    if (target == null || _saving) return;
    final confirmed = await confirmDeleteAddress(context, target);
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    final err = await app.address.deleteAddress(target.id);
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      _showSnack(err);
      return;
    }
    _showSnack('Alamat berhasil dihapus.', color: AppColors.brand);
    Navigator.pop(context);
  }

  Future<void> _handleSave(AppControllers app) async {
    if (_saving) return;
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.address;
    final draft = UserAddress(
      id: existing?.id ?? '',
      userId: existing?.userId ?? app.auth.userId,
      label: _labelCtrl.text.trim(),
      recipientName: _recipientCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      fullAddress: _fullAddressCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      isPrimary: _isPrimary,
      createdAt: existing?.createdAt ?? '',
    );

    setState(() => _saving = true);
    final err = _isEdit
        ? await app.address.updateAddress(draft)
        : await app.address.addAddress(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      _showSnack(err);
      return;
    }
    _showSnack(
      _isEdit ? 'Alamat berhasil diperbarui.' : 'Alamat berhasil ditambahkan.',
      color: AppColors.brand,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final existing = widget.address;
    final canDelete = existing != null &&
        (!existing.isPrimary || app.address.addresses.length == 1);
    final isLockedPrimary = (!_isEdit && !app.address.hasAddresses) ||
        (_isEdit && (existing?.isPrimary ?? false));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Alamat' : 'Tambah Alamat'),
        actions: [
          if (canDelete)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.highlight),
              tooltip: 'Hapus alamat',
              onPressed: _saving ? null : () => _handleDelete(app),
            ),
        ],
      ),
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
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pinpoint Lokasi',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        AddressPinpointStatus(hasPinpoint: _hasPinpoint),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_hasPinpoint) ...[
                      SizedBox(
                        height: 150,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: IgnorePointer(
                            child: FlutterMap(
                              key: ValueKey('$_latitude,$_longitude'),
                              options: MapOptions(
                                initialCenter: LatLng(_latitude!, _longitude!),
                                initialZoom: 16,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate: kOsmTileUrl,
                                  userAgentPackageName: kOsmUserAgent,
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: LatLng(_latitude!, _longitude!),
                                      width: 38,
                                      height: 38,
                                      alignment: Alignment.topCenter,
                                      child: const Icon(
                                        Icons.location_on,
                                        color: AppColors.highlight,
                                        size: 38,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Lat: ${_latitude!.toStringAsFixed(6)}, '
                        'Lng: ${_longitude!.toStringAsFixed(6)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.gray),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : () => _openMapPicker(app),
                        icon: const Icon(Icons.map_outlined, size: 18, color: AppColors.brand),
                        label: Text(
                          _hasPinpoint ? 'Ubah Pinpoint di Peta' : 'Pilih Lokasi di Peta',
                          style: const TextStyle(color: AppColors.brand),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detail Alamat',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    LabeledField(
                      label: 'Label Alamat *',
                      controller: _labelCtrl,
                      hint: 'Contoh: Rumah, Kantor, Kos',
                      onChanged: (_) => setState(() {}),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Label alamat belum diisi.' : null,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _kLabelSuggestions.map((label) {
                        final active =
                            _labelCtrl.text.trim().toLowerCase() == label.toLowerCase();
                        return ChoiceChip(
                          label: Text(label),
                          selected: active,
                          selectedColor: AppColors.brand,
                          backgroundColor: AppColors.pureWhite,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? AppColors.pureWhite : AppColors.black,
                          ),
                          side: const BorderSide(color: AppColors.lightGray),
                          onSelected: (_) => setState(() => _labelCtrl.text = label),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    LabeledField(
                      label: 'Nama Penerima *',
                      controller: _recipientCtrl,
                      hint: 'Nama lengkap penerima',
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return 'Nama penerima belum diisi.';
                        if (text.length < 2) return 'Minimal 2 karakter.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    LabeledField(
                      label: 'Nomor Telepon *',
                      controller: _phoneCtrl,
                      hint: '081234567890 atau 6281234567890',
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(15),
                      ],
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return 'Nomor telepon belum diisi.';
                        if (!isValidAddressPhone(text)) {
                          return 'Gunakan awalan 08 atau 628 dengan format yang valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    LabeledField(
                      label: 'Alamat Lengkap *',
                      controller: _fullAddressCtrl,
                      hint: 'Nama jalan, nomor rumah, RT/RW, kelurahan, kecamatan, kota',
                      maxLines: 3,
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return 'Alamat lengkap belum diisi.';
                        if (text.length < 10) return 'Minimal 10 karakter.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    LabeledField(
                      label: 'Catatan untuk Kurir (Opsional)',
                      controller: _noteCtrl,
                      hint: 'Warna rumah, patokan, pesan khusus',
                    ),
                    const SizedBox(height: 10),
                    if (isLockedPrimary)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _isEdit
                              ? 'Alamat ini adalah Alamat Utama.'
                              : 'Alamat pertama otomatis dijadikan Alamat Utama.',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brand,
                          ),
                        ),
                      )
                    else
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.brand,
                        title: const Text(
                          'Jadikan Alamat Utama',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        value: _isPrimary,
                        onChanged: (v) => setState(() => _isPrimary = v),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : () => _handleSave(app),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.pureWhite,
                        ),
                      )
                    : const Text('Simpan Alamat'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
