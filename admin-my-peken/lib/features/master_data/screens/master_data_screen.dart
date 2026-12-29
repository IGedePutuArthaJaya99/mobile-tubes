import 'package:flutter/material.dart';
import '../../../app/admin_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/managed_store.dart';
import '../models/managed_user.dart';
import '../widgets/master_data_tiles.dart';
import '../widgets/suspend_confirm_dialog.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({super.key});

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen> {
  final _searchCtrl = TextEditingController();
  String _statusFilter = 'semua';
  bool _busy = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

// kerangka notif
  void _showNotice(String text, {Color color = AppColors.highlight}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  Future<void> _runAction(
    Future<void> Function() task,
    String successMsg, {
    Color color = AppColors.highlight,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await task();
      _showNotice(successMsg, color: color);
    } catch (_) {
      _showNotice('Aksi gagal diproses. Periksa koneksi internet.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

// notif berhasil suspend
  Future<void> _suspendUser(ManagedUser user) async {
    if (_busy) return;
    final result = await showSuspendDialog(context, targetName: user.username, isStore: false);
    if (result == null || !mounted) return;
    await _runAction(
      () => AdminScope.of(context).suspendUser(
        userId: user.id,
        type: result.type,
        until: result.until,
        reason: result.reason,
      ),
      'Akun @${user.username} berhasil disuspend (${result.until}).',
    );
  }

// notif berhasil aktifkan user
  Future<void> _activateUser(ManagedUser user) => _runAction(
    () => AdminScope.of(context).activateUser(user.id),
    'Akun @${user.username} berhasil diaktifkan kembali.',
    color: AppColors.brand,
  );


// notif berhasil suspend
  Future<void> _suspendStore(ManagedStore store) async {
    if (_busy) return;
    final result = await showSuspendDialog(context, targetName: store.namaToko, isStore: true);
    if (result == null || !mounted) return;
    await _runAction(
      () => AdminScope.of(context).suspendStore(
        storeId: store.id,
        type: result.type,
        until: result.until,
        reason: result.reason,
      ),
      'Toko "${store.namaToko}" berhasil disuspend (${result.until}).',
    );
  }

// notif berhasil aktifkan
  Future<void> _activateStore(ManagedStore store) => _runAction(
    () => AdminScope.of(context).activateStore(store.id),
    'Toko "${store.namaToko}" berhasil diaktifkan kembali.',
    color: AppColors.brand,
  );

  Future<void> _deleteUser(ManagedUser user) async {
    if (_busy) return;

    // pop up konfirmasi delete akun
    final ok = await showDeleteConfirmDialog(
      context,
      title: 'Hapus Akun Pengguna',
      message: 'Hapus akun @${user.username} secara permanen? Data toko dan KYC terkait juga akan ikut terhapus.',
    );
    if (!ok || !mounted) return;
    await _runAction(

      // notif berhasil hapus user
      () => AdminScope.of(context).deleteUser(user.id),
      'Akun @${user.username} berhasil dihapus.',
    );
  }

  Future<void> _deleteStore(ManagedStore store) async {
    if (_busy) return;

    // pop up konfirmasi delete toko
    final ok = await showDeleteConfirmDialog(
      context,
      title: 'Hapus Toko',
      message: 'Hapus toko "${store.namaToko}" secara permanen? Role pemilik @${store.ownerUsername} akan kembali menjadi Pembeli.',
    );
    if (!ok || !mounted) return;
    await _runAction(

      // notif berhasil hapus toko
      () => AdminScope.of(context).deleteStore(store),
      'Toko "${store.namaToko}" berhasil dihapus.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();

// menyaring user yg muncul di card
    final users = state.users.where((u) {
      final statusOk = _statusFilter == 'semua' || u.status == _statusFilter;
      final qOk = query.isEmpty ||
          u.username.toLowerCase().contains(query) ||
          u.phone.contains(query) ||
          u.roleLabel.toLowerCase().contains(query);
      return statusOk && qOk;
    }).toList();

// menyaring toko yg muncul di card
    final stores = state.stores.where((s) {
      final statusOk = _statusFilter == 'semua' || s.status == _statusFilter;
      final qOk = query.isEmpty ||
          s.namaToko.toLowerCase().contains(query) ||
          s.ownerUsername.toLowerCase().contains(query) ||
          s.kabupaten.toLowerCase().contains(query);
      return statusOk && qOk;
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: AppColors.pureWhite,
            child: TabBar(
              labelColor: AppColors.brand,
              unselectedLabelColor: AppColors.gray,
              indicatorColor: AppColors.brand,
              tabs: [

                // header nya
                Tab(text: 'Pengguna (${state.users.length})'),
                Tab(text: 'Toko (${state.stores.length})'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(

                      // searchbarnya
                      hintText: 'Cari username, no. WA, atau toko...',
                      prefixIcon: Icon(Icons.search, size: 18),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 118,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(_statusFilter),
                    initialValue: _statusFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(isDense: true),
                    items: const [

                      // dropdown itemnya
                      DropdownMenuItem(value: 'semua', child: Text('Semua', style: TextStyle(fontSize: 12))),
                      DropdownMenuItem(value: 'active', child: Text('Aktif', style: TextStyle(fontSize: 12))),
                      DropdownMenuItem(value: 'suspended', child: Text('Disuspend', style: TextStyle(fontSize: 12))),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _statusFilter = v);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(

            // Kondisi page jika kosong

            child: TabBarView(
              children: [
                users.isEmpty
                    ? const EmptyView(icon: Icons.people_outline, message: 'Tidak ada data pengguna.')
                    : ListView.separated(

                      // card untuk nampilin pengguna di master data
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => UserMasterTile(
                          user: users[i],
                          onSuspend: () => _suspendUser(users[i]),
                          onActivate: () => _activateUser(users[i]),
                          onDelete: () => _deleteUser(users[i]),
                        ),
                      ),
                stores.isEmpty
                    ? const EmptyView(icon: Icons.storefront_outlined, message: 'Tidak ada data toko.')
                    : ListView.separated(

                      // card untuk nampilin toko di verifikasi toko
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                        itemCount: stores.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => StoreMasterTile(
                          store: stores[i],
                          onSuspend: () => _suspendStore(stores[i]),
                          onActivate: () => _activateStore(stores[i]),
                          onDelete: () => _deleteStore(stores[i]),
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
