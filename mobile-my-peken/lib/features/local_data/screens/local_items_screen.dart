import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../app/app_scope.dart';
import '../../../core/services/sql_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

/// Halaman CRUD Catatan Lokal berbasis SQLite (Modul 11).
///
/// Data disimpan di perangkat Android dan dipisahkan per akun lewat `ownerUid`.
class LocalItemsScreen extends StatefulWidget {
  const LocalItemsScreen({super.key});

  @override
  State<LocalItemsScreen> createState() => _LocalItemsScreenState();
}

class _LocalItemsScreenState extends State<LocalItemsScreen> {
  List<Map<String, dynamic>> _items = [];
  String _ownerUid = '';
  bool _initialized = false;
  bool _loading = true;
  String? _error;

  bool get _sqliteSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _ownerUid = AppScope.of(context).auth.userId;
    if (_sqliteSupported && _ownerUid.isNotEmpty) {
      _refreshItems();
    } else {
      _loading = false;
    }
  }

  Future<void> _refreshItems() async {
    if (!_sqliteSupported || _ownerUid.isEmpty) return;
    try {
      final data = await SQLHelper.getItems(ownerUid: _ownerUid);
      if (!mounted) return;
      setState(() {
        _items = data;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal membaca data lokal: $e';
        _loading = false;
      });
    }
  }

  Future<void> _openForm([Map<String, dynamic>? item]) async {
    final result = await showDialog<_ItemFormResult>(
      context: context,
      builder: (_) => _ItemFormDialog(
        initialTitle: (item?['title'] ?? '').toString(),
        initialDescription: (item?['description'] ?? '').toString(),
        isEdit: item != null,
      ),
    );
    if (result == null || !mounted) return;

    try {
      if (item == null) {
        await SQLHelper.createItem(
          result.title,
          result.description,
          ownerUid: _ownerUid,
        );
      } else {
        await SQLHelper.updateItem(
          item['id'] as int,
          result.title,
          result.description,
          ownerUid: _ownerUid,
        );
      }
      await _refreshItems();
      if (!mounted) return;
      _showSnack(
        item == null
            ? 'Catatan berhasil ditambahkan.'
            : 'Catatan berhasil diperbarui.',
      );
    } catch (e) {
      if (!mounted) return;
      _showSnack('Gagal menyimpan catatan: $e', isError: true);
    }
  }

  Future<void> _deleteItem(Map<String, dynamic> item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text(
          'Catatan "${item['title'] ?? ''}" akan dihapus dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.highlight,
              foregroundColor: AppColors.pureWhite,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await SQLHelper.deleteItem(item['id'] as int, ownerUid: _ownerUid);
      await _refreshItems();
      if (!mounted) return;
      _showSnack('Catatan berhasil dihapus.');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Gagal menghapus catatan: $e', isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.highlight : AppColors.brand,
        ),
      );
  }

  String _formatDate(Object? value) {
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return '-';
    final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (parsed == null) return raw;
    String p(int n) => n.toString().padLeft(2, '0');
    return '${p(parsed.day)}/${p(parsed.month)}/${parsed.year} '
        '${p(parsed.hour)}:${p(parsed.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final canUseSqlite = _sqliteSupported && _ownerUid.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Lokal (SQLite)')),
      floatingActionButton: canUseSqlite
          ? FloatingActionButton(
              onPressed: () => _openForm(),
              backgroundColor: AppColors.brand,
              foregroundColor: AppColors.pureWhite,
              child: const Icon(Icons.add),
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_ownerUid.isEmpty) {
      return const EmptyView(
        icon: Icons.lock_outline,
        message: 'Silakan masuk terlebih dahulu untuk membuka Catatan Lokal milik akun kamu.',
      );
    }
    if (!_sqliteSupported) {
      return const EmptyView(
        icon: Icons.storage_outlined,
        message:
            'Fitur SQLite hanya tersedia di perangkat Android.\nJalankan aplikasi di HP/emulator Android untuk mencoba CRUD data lokal.',
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return EmptyView(
        icon: Icons.error_outline,
        message: _error!,
        actionLabel: 'Coba Lagi',
        onAction: _refreshItems,
      );
    }
    if (_items.isEmpty) {
      return const EmptyView(
        icon: Icons.note_add_outlined,
        message: 'Belum ada catatan lokal.\nTekan tombol + untuk menambah catatan baru.',
      );
    }
    return RefreshIndicator(
      onRefresh: _refreshItems,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _items[index];
          final title = (item['title'] ?? '').toString();
          final description = (item['description'] ?? '').toString().trim();
          return AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined, color: AppColors.brand),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (description.isNotEmpty) Text(description),
                  const SizedBox(height: 2),
                  Text(
                    'Dibuat: ${_formatDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 11, color: AppColors.gray),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_outlined, color: AppColors.brand),
                    onPressed: () => _openForm(item),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline, color: AppColors.highlight),
                    onPressed: () => _deleteItem(item),
                  ),
                ],
              ),
              onTap: () => _openForm(item),
            ),
          );
        },
      ),
    );
  }
}

class _ItemFormResult {
  const _ItemFormResult({required this.title, required this.description});

  final String title;
  final String description;
}

class _ItemFormDialog extends StatefulWidget {
  const _ItemFormDialog({
    required this.initialTitle,
    required this.initialDescription,
    required this.isEdit,
  });

  final String initialTitle;
  final String initialDescription;
  final bool isEdit;

  @override
  State<_ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<_ItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _descriptionCtrl = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _ItemFormResult(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isEdit ? 'Ubah Catatan' : 'Tambah Catatan'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LabeledField(
              label: 'Judul *',
              controller: _titleCtrl,
              hint: 'Contoh: Belanja Pasar',
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Judul belum diisi.';
                if (v.trim().length > 80) return 'Judul maksimal 80 karakter.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Deskripsi',
              controller: _descriptionCtrl,
              hint: 'Opsional',
              maxLines: 3,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      ElevatedButton(
        onPressed: _submit,
        child: Text(widget.isEdit ? 'Simpan Perubahan' : 'Simpan'),
      ),
    ],
  );
}
