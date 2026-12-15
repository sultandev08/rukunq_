import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/transaction_tile.dart';

class CashBalancePage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const CashBalancePage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final recentTx = store.transactions.take(6).toList();
    final recentMonths = store.annualRecaps.where((m) => m.monthIndex >= 8).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Saldo Kas',
            subtitle:
                'Transparansi keuangan ${AppConstants.rtRegion} terlihat oleh seluruh warga',
          ),
          const SizedBox(height: 20),

          // 3 Kartu Ringkasan Saldo
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Saldo Kas Saat Ini',
                  value: CurrencyFormatter.format(store.currentCashBalance),
                  subtitle: 'Per ${AppConstants.currentShortDateLabel}',
                  icon: Icons.account_balance_wallet_rounded,
                  highlight: true,
                ),
                MetricCard(
                  title: 'Pemasukan Desember',
                  value: CurrencyFormatter.format(store.decemberIncome),
                  subtitle: '${store.paidResidentsDecember.length} iuran warga',
                  valueColor: AppColors.success,
                  icon: Icons.trending_up_rounded,
                ),
                MetricCard(
                  title: 'Pengeluaran Desember',
                  value: CurrencyFormatter.format(store.decemberExpense),
                  subtitle: '${store.decemberExpenseCount} transaksi',
                  valueColor: AppColors.danger,
                  icon: Icons.trending_down_rounded,
                ),
              ];

              if (constraints.maxWidth < 760) {
                return Column(
                  children: [
                    cards[0],
                    const SizedBox(height: 12),
                    cards[1],
                    const SizedBox(height: 12),
                    cards[2],
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 14),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 14),
                  Expanded(child: cards[2]),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Transaksi Desember 2026
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Transaksi Desember 2026',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppButton(
                      label: 'Lihat Semua Riwayat',
                      isOutlined: true,
                      onPressed: () => onNavigateTab(2),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                ...List.generate(recentTx.length, (i) {
                  return TransactionTile(
                    transaction: recentTx[i],
                    showDivider: i < recentTx.length - 1,
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Saldo Akhir per Bulan (Agustus - Desember 2026)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo Akhir per Bulan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(AppColors.background),
                    columns: const [
                      DataColumn(label: Text('Bulan')),
                      DataColumn(label: Text('Saldo Awal'), numeric: true),
                      DataColumn(label: Text('Pemasukan'), numeric: true),
                      DataColumn(label: Text('Pengeluaran'), numeric: true),
                      DataColumn(label: Text('Saldo Akhir'), numeric: true),
                    ],
                    rows: recentMonths.map((recap) {
                      return DataRow(
                        cells: [
                          DataCell(Text(
                            '${recap.monthName.replaceAll(' (berjalan)', '')} 2026',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          )),
                          DataCell(
                              Text(CurrencyFormatter.format(recap.openingBalance))),
                          DataCell(Text(
                            CurrencyFormatter.format(recap.income),
                            style: const TextStyle(color: AppColors.success),
                          )),
                          DataCell(Text(
                            CurrencyFormatter.format(recap.expense),
                            style: const TextStyle(color: AppColors.danger),
                          )),
                          DataCell(Text(
                            CurrencyFormatter.format(recap.closingBalance),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          )),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Desember 2026 masih berjalan; angka terakhir diperbarui ${AppConstants.currentShortDateLabel}.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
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