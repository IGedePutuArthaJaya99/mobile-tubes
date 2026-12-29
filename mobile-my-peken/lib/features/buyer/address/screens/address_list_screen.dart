import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../models/user_address.dart';
import '../widgets/address_card.dart';
import 'address_form_screen.dart';

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({super.key});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _pendingSelectedId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {Color color = AppColors.brand}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  void _openForm({UserAddress? address}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddressFormScreen(address: address)),
    );
  }

  void _showMoreOptions(BuildContext context, AppControllers app, UserAddress address) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.star_outline, color: AppColors.brand),
              title: const Text('Jadikan Alamat Utama'),
              onTap: () async {
                Navigator.pop(ctx);
                final err = await app.address.setPrimaryAddress(address.id);
                if (err != null) {
                  _showSnack(err, color: AppColors.highlight);
                } else {
                  setState(() => _pendingSelectedId = address.id);
                  _showSnack('Alamat utama berhasil diubah.');
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.highlight),
              title: const Text(
                'Hapus Alamat',
                style: TextStyle(color: AppColors.highlight),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await confirmDeleteAddress(context, address);
                if (!confirmed || !mounted) return;
                final err = await app.address.deleteAddress(address.id);
                if (err != null) {
                  _showSnack(err, color: AppColors.highlight);
                } else {
                  if (_pendingSelectedId == address.id) {
                    setState(() => _pendingSelectedId = null);
                  }
                  _showSnack('Alamat berhasil dihapus.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSelection(AppControllers app, String? effectiveId) {
    if (effectiveId == null) return;
    UserAddress? selected;
    for (final item in app.address.addresses) {
      if (item.id == effectiveId) {
        selected = item;
        break;
      }
    }
    if (selected == null) return;
    app.address.selectAddress(selected.id);
    Navigator.pop(context, selected);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final allAddresses = app.address.addresses;
    final filtered = allAddresses.where((a) => a.matchesQuery(_query)).toList();
    final hasPending = _pendingSelectedId != null &&
        allAddresses.any((a) => a.id == _pendingSelectedId);
    final effectiveSelectedId = hasPending
        ? _pendingSelectedId
        : app.address.selectedAddressId;
    final canConfirm = effectiveSelectedId != null &&
        effectiveSelectedId != app.address.selectedAddressId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Alamat'),
        actions: [
          TextButton(
            onPressed: () => _openForm(),
            child: const Text(
              'Tambah Alamat',
              style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari alamat',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.gray),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: app.address.isLoading && !app.address.hasAddresses
                ? const Center(child: CircularProgressIndicator())
                : !app.address.hasAddresses
                ? EmptyView(
                    icon: Icons.location_on_outlined,
                    message: 'Belum ada alamat tersimpan.\nTambahkan alamat pengiriman kamu.',
                    actionLabel: 'Tambah Alamat',
                    onAction: () => _openForm(),
                  )
                : filtered.isEmpty
                ? const EmptyView(
                    icon: Icons.search_off,
                    message: 'Alamat tidak ditemukan.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final address = filtered[index];
                      return AddressCard(
                        address: address,
                        isSelected: address.id == effectiveSelectedId,
                        onSelect: () => setState(() => _pendingSelectedId = address.id),
                        onEdit: () => _openForm(address: address),
                        onMore: address.isPrimary
                            ? null
                            : () => _showMoreOptions(context, app, address),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: app.address.hasAddresses
          ? Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.pureWhite,
                border: Border(top: BorderSide(color: AppColors.lightGray)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: AppColors.brand.withValues(alpha: 0.35),
                      disabledForegroundColor: AppColors.pureWhite,
                    ),
                    onPressed: canConfirm
                        ? () => _confirmSelection(app, effectiveSelectedId)
                        : null,
                    child: const Text('Pilih Alamat'),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
