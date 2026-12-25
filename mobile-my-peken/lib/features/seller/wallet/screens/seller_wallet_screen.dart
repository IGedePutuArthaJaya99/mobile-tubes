import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/wallet_widgets.dart';
import '../data/seller_wallet_seed.dart';

class SellerWalletScreen extends StatelessWidget {
  const SellerWalletScreen({super.key});

  void _openAddExpense(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _ExpenseSheetBody(
        onSave: (date, note, amount) => AppScope.of(context).wallet.addExpense(
          date: date,
          note: note,
          amount: amount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final wallet = app.wallet;
    final maxSale = wallet.monthlySales.fold<int>(
      1,
      (m, s) => s.totalPenjualan > m ? s.totalPenjualan : m,
    );

    final salesByMonth = {for (final s in wallet.monthlySales) s.bulan: s.totalPenjualan};
    final expenseByMonth = <String, int>{};
    for (final e in wallet.expenses) {
      final month = e.tanggal.length >= 7 ? e.tanggal.substring(0, 7) : e.tanggal;
      expenseByMonth[month] = (expenseByMonth[month] ?? 0) + e.jumlah;
    }
    final allMonths = ({...salesByMonth.keys, ...expenseByMonth.keys}.toList()..sort()).reversed.toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        WalletHeaderCard(
          title: 'Saldo Toko Kamu',
          balance: wallet.sellerBalance,
          subtitle: '${app.kyc.storeName} · ${app.kyc.bankName}',
          buttonLabel: 'Tarik Dana',
          onPressed: () => showWithdrawSheet(
            context: context,
            title: 'Tarik Dana Toko',
            balance: wallet.sellerBalance,
            minAmount: kSellerMinWithdraw,
            maxAmount: kSellerMaxWithdraw,
            lockedBank: app.kyc.bankName,
            lockedAccount: app.kyc.accountNumber,
            onSubmit: (amount, bank, account) => wallet.withdrawSeller(
              amount: amount,
              bankName: bank,
              accountNumber: account,
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pendapatan Kotor Penjualan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              ...wallet.monthlySales.map((s) {
                final ratio = s.totalPenjualan / maxSale;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatMonthLabel(s.bulan),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: AppColors.gray),
                            ),
                          ),
                          Text(
                            formatRupiah(s.totalPenjualan),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: AppColors.lightGray.withValues(alpha: 0.5),
                          color: AppColors.brand,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pendapatan Bersih & Pengeluaran',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openAddExpense(context),
                    child: const Text('+ Catat'),
                  ),
                ],
              ),
              ...allMonths.take(5).map((bulan) {
                final gross = salesByMonth[bulan] ?? 0;
                final exp = expenseByMonth[bulan] ?? 0;
                final net = gross - exp;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.lightGray),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(formatMonthLabel(bulan), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Pengeluaran', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: AppColors.gray)),
                            ),
                            Text(
                              formatRupiah(exp, prefix: '- '),
                              style: const TextStyle(fontSize: 12, color: AppColors.highlight, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Bersih', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                            Text(
                              formatRupiah(net),
                              style: TextStyle(
                                fontSize: 12,
                                color: net >= 0 ? AppColors.brand : AppColors.highlight,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        WithdrawHistoryCard(records: wallet.sellerWithdrawals),
      ],
    );
  }
}

class _ExpenseSheetBody extends StatefulWidget {
  const _ExpenseSheetBody({required this.onSave});

  final void Function(String date, String note, int amount) onSave;

  @override
  State<_ExpenseSheetBody> createState() => _ExpenseSheetBodyState();
}

class _ExpenseSheetBodyState extends State<_ExpenseSheetBody> {
  final _dateCtrl = TextEditingController(text: formatTodayDate());
  final _noteCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _dateCtrl.dispose();
    _noteCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(onlyDigits(_amountCtrl.text)) ?? 0;
    if (_noteCtrl.text.trim().isEmpty || amount <= 0) {
      setState(() => _error = 'Isi keterangan dan nominal pengeluaran yang valid.');
      return;
    }
    widget.onSave(_dateCtrl.text.trim(), _noteCtrl.text.trim(), amount);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(context).viewInsets.bottom + 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tambah Pengeluaran Toko', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        LabeledField(label: 'Tanggal (YYYY-MM-DD)', controller: _dateCtrl),
        const SizedBox(height: 10),
        LabeledField(label: 'Keterangan', controller: _noteCtrl, hint: 'Contoh: Biaya packaging'),
        const SizedBox(height: 10),
        LabeledField(label: 'Jumlah (Rp)', controller: _amountCtrl, prefixText: 'Rp ', keyboardType: TextInputType.number),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(_error!, style: const TextStyle(fontSize: 12, color: AppColors.highlight)),
        ],
        const SizedBox(height: 14),
        ElevatedButton(onPressed: _submit, child: const Text('Simpan Pengeluaran')),
      ],
    ),
  );
}
