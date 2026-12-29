import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

Future<String?> showRejectKycDialog(BuildContext context, String storeName) =>
    showDialog<String>(
      context: context,
      builder: (_) => _RejectKycDialog(storeName: storeName),
    );

class _RejectKycDialog extends StatefulWidget {
  const _RejectKycDialog({required this.storeName});

  final String storeName;

  @override
  State<_RejectKycDialog> createState() => _RejectKycDialogState();
}

class _RejectKycDialogState extends State<_RejectKycDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _confirm() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _reasonCtrl.text.trim());
  }



  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.pureWhite,


    // Tolak Pengajuan Toko bar
    title: const Text('Tolak Pengajuan Toko', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    content: Form(
      key: _formKey,
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(

    // sub bar 
            'Tuliskan alasan penolakan untuk toko "${widget.storeName}" agar penjual dapat memperbaikinya.',
            style: const TextStyle(fontSize: 12, color: AppColors.gray),
          ),
          const SizedBox(height: 12),
          LabeledField(

    // Label alasan dan fieldnya
            label: 'Alasan Penolakan *',
            controller: _reasonCtrl,
            hint: 'Contoh: Foto KTP buram atau nama rekening tidak sesuai',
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

    
    // Batal atau kirim penolakan
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.highlight),
        onPressed: _confirm,
        child: const Text('Kirim Penolakan'),
      ),
    ],
  );
}
