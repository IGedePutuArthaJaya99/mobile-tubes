import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/wallet_widgets.dart';
import '../data/buyer_wallet_seed.dart';

class BuyerWalletScreen extends StatelessWidget {
  const BuyerWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final wallet = app.wallet;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        WalletHeaderCard(
          title: 'Saldo Kamu',
          balance: wallet.buyerBalance,
          subtitle: app.auth.userName,
          buttonLabel: 'Tarik Saldo',
          metrics: [
            (label: 'Total Refund Masuk', value: formatRupiah(wallet.totalRefund, prefix: '+ ')),
            (label: 'Total Ditarik', value: formatRupiah(wallet.totalBuyerWithdrawn, prefix: '- ')),
          ],
          onPressed: () => showWithdrawSheet(
            context: context,
            title: 'Tarik Saldo',
            balance: wallet.buyerBalance,
            minAmount: kBuyerMinWithdraw,
            onSubmit: (amount, bank, account) => wallet.withdrawBuyer(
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
              const Text('Daftar Refund Masuk', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              ...wallet.refunds.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.namaProduk,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            formatRupiah(r.jumlah, prefix: '+ '),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brand,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${r.tanggal} · ${r.alasan}',
                        style: const TextStyle(fontSize: 11, color: AppColors.gray),
                      ),
                      const SizedBox(height: 6),
                      const Divider(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        WithdrawHistoryCard(records: wallet.buyerWithdrawals),
      ],
    );
  }
}
