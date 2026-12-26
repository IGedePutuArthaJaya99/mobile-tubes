import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

class SuspendInput {
  const SuspendInput({
    required this.type,
    required this.until,
    required this.reason,
  });

  final String type, until, reason;
}

Future<SuspendInput?> showSuspendDialog(
  BuildContext context, {
  required String targetName,
  required bool isStore,
}) => showDialog<SuspendInput>(
  context: context,
  builder: (_) => _SuspendConfirmDialog(targetName: targetName, isStore: isStore),
);

class _SuspendConfirmDialog extends StatefulWidget {
  const _SuspendConfirmDialog({
    required this.targetName,
    required this.isStore,
  });

  final String targetName;
  final bool isStore;

  @override
  State<_SuspendConfirmDialog> createState() => _SuspendConfirmDialogState();
}

class _SuspendConfirmDialogState extends State<_SuspendConfirmDialog> {
  static const _types = ['Sementara', 'Permanen'];
  static const _durations = ['3 Hari', '7 Hari', '14 Hari', '30 Hari'];

  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  String _type = _types.first;
  String _duration = _durations[1];
  bool _submitted = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _confirm() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      SuspendInput(
        type: _type,
        until: _type == 'Sementara' ? _duration : 'Permanen',
        reason: _reasonCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isStore ? 'Konfirmasi Suspend Toko' : 'Konfirmasi Suspend Akun';
    final impact = widget.isStore
        ? 'Etalase "${widget.targetName}" akan disembunyikan, namun pemilik tetap dapat login sebagai Pembeli.'
        : 'Akses login akun "${widget.targetName}" akan diblokir dan tidak dapat masuk ke MyPeken.';

    return AlertDialog(
      backgroundColor: AppColors.pureWhite,
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.highlight.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  impact,
                  style: const TextStyle(fontSize: 12, color: AppColors.black),
                ),
              ),
              const SizedBox(height: 12),
              LabeledDropdown<String>(
                label: 'Jenis Suspend *',
                value: _type,
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _type = v),
              ),
              if (_type == 'Sementara') ...[
                const SizedBox(height: 10),
                LabeledDropdown<String>(
                  label: 'Durasi Suspend *',
                  value: _duration,
                  items: _durations.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (v) => setState(() => _duration = v),
                ),
              ],
              const SizedBox(height: 10),
              LabeledField(
                label: 'Alasan Suspend *',
                controller: _reasonCtrl,
                hint: 'Tuliskan pelanggaran atau alasan suspend',
                maxLines: 3,
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (text.isEmpty) return 'Belum diisi.';
                  if (text.length < 5) return 'Minimal 5 karakter.';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.highlight),
          onPressed: _confirm,
          child: const Text('Konfirmasi Suspend'),
        ),
      ],
    );
  }
}
