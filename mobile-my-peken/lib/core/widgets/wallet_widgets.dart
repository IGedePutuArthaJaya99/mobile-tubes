import 'package:flutter/material.dart';
import '../../features/wallet/models/wallet_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';

class WalletHeaderCard extends StatelessWidget {
  const WalletHeaderCard({
    super.key,
    required this.title,
    required this.balance,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.metrics = const [],
  });

  final String title, subtitle, buttonLabel;
  final int balance;
  final VoidCallback onPressed;
  final List<({String label, String value})> metrics;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.brand,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(balance),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.pureWhite,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.brand,
              ),
              onPressed: onPressed,
              child: Text(buttonLabel),
            ),
          ],
        ),
        if (metrics.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: metrics
                .map(
                  (m) => Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
                        Text(
                          m.value,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.pureWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    ),
  );
}

class WithdrawHistoryCard extends StatelessWidget {
  const WithdrawHistoryCard({super.key, required this.records});

  final List<WithdrawRecord> records;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Penarikan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (records.isEmpty)
          const Text('Belum ada riwayat penarikan.', style: TextStyle(fontSize: 13, color: AppColors.gray))
        else
          ...records.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatRupiah(item.jumlah),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                      StatusBadge(status: item.status),
                    ],
                  ),
                  Text(
                    '${item.namaBank} · ${item.nomorRekening} · ${item.tanggal}',
                    style: const TextStyle(fontSize: 11, color: AppColors.gray),
                  ),
                  if (item.alasan != null)
                    Text(item.alasan!, style: const TextStyle(fontSize: 11, color: AppColors.highlight)),
                  const SizedBox(height: 6),
                  const Divider(),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

void showWithdrawSheet({
  required BuildContext context,
  required String title,
  required int balance,
  required int minAmount,
  int? maxAmount,
  String? lockedBank,
  String? lockedAccount,
  required String? Function(int amount, String bank, String account) onSubmit,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => _WithdrawSheetBody(
      title: title,
      balance: balance,
      minAmount: minAmount,
      maxAmount: maxAmount,
      lockedBank: lockedBank,
      lockedAccount: lockedAccount,
      onSubmit: onSubmit,
    ),
  );
}

class _WithdrawSheetBody extends StatefulWidget {
  const _WithdrawSheetBody({
    required this.title,
    required this.balance,
    required this.minAmount,
    this.maxAmount,
    this.lockedBank,
    this.lockedAccount,
    required this.onSubmit,
  });

  final String title;
  final int balance, minAmount;
  final int? maxAmount;
  final String? lockedBank, lockedAccount;
  final String? Function(int amount, String bank, String account) onSubmit;

  @override
  State<_WithdrawSheetBody> createState() => _WithdrawSheetBodyState();
}

class _WithdrawSheetBodyState extends State<_WithdrawSheetBody> {
  final _amountCtrl = TextEditingController();
  late final _bankCtrl = TextEditingController(text: widget.lockedBank ?? '');
  late final _rekCtrl = TextEditingController(text: widget.lockedAccount ?? '');
  String? _errorText;

  bool get _locked => widget.lockedBank != null && widget.lockedAccount != null;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _bankCtrl.dispose();
    _rekCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nominal = int.tryParse(onlyDigits(_amountCtrl.text)) ?? 0;
    if (nominal <= 0 || _bankCtrl.text.trim().isEmpty || _rekCtrl.text.trim().isEmpty) {
      setState(() => _errorText = 'Lengkapi nominal, nama bank, dan nomor rekening.');
      return;
    }
    final err = widget.onSubmit(nominal, _bankCtrl.text.trim(), _rekCtrl.text.trim());
    if (err != null) {
      setState(() => _errorText = err);
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Penarikan berhasil diproses!'),
        backgroundColor: AppColors.brand,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(context).viewInsets.bottom + 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        Text(
          'Saldo: ${formatRupiah(widget.balance)} · Min: ${formatRupiah(widget.minAmount)}'
          '${widget.maxAmount != null ? ' · Maks: ${formatRupiah(widget.maxAmount!)}' : ''}',
          style: const TextStyle(fontSize: 12, color: AppColors.gray),
        ),
        const SizedBox(height: 12),
        LabeledField(
          label: 'Jumlah Penarikan',
          controller: _amountCtrl,
          hint: 'Masukkan nominal',
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        LabeledField(label: 'Nama Bank', controller: _bankCtrl, hint: 'Bank BCA', readOnly: _locked),
        const SizedBox(height: 8),
        LabeledField(
          label: 'Nomor Rekening',
          controller: _rekCtrl,
          hint: '1234-5678-9012',
          keyboardType: TextInputType.number,
          readOnly: _locked,
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 6),
          Text(_errorText!, style: const TextStyle(fontSize: 12, color: AppColors.highlight)),
        ],
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _submit, child: Text(widget.title)),
      ],
    ),
  );
}
