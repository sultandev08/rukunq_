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
import '../widgets/monthly_recap_table.dart';

class AnnualReportPage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const AnnualReportPage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Rekap Tahunan',
            subtitle:
                'Ringkasan keuangan kas ${AppConstants.rtRegion} tahun 2026',
            trailing: AppButton(
              label: 'Lihat Riwayat Transaksi',
              isOutlined: true,
              onPressed: () => onNavigateTab(2),
            ),
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Total Pemasukan',
                  value: CurrencyFormatter.format(store.totalAnnualIncome),
                  subtitle: 'Januari–10 Desember 2026',
                  valueColor: AppColors.success,
                  icon: Icons.trending_up_rounded,
                ),
                MetricCard(
                  title: 'Total Pengeluaran',
                  value: CurrencyFormatter.format(store.totalAnnualExpense),
                  subtitle: 'kebersihan, listrik, dan kegiatan',
                  valueColor: AppColors.danger,
                  icon: Icons.trending_down_rounded,
                ),
                MetricCard(
                  title: 'Saldo Kas Saat Ini',
                  value: CurrencyFormatter.format(store.currentCashBalance),
                  subtitle:
                      'saldo awal tahun ${CurrencyFormatter.format(AppConstants.initialYearOpeningBalance)}',
                  highlight: true,
                  icon: Icons.account_balance_wallet_rounded,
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

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rekap per Bulan 2026',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                MonthlyRecapTable(recaps: store.annualRecaps),
                const SizedBox(height: 12),
                const Text(
                  'Angka Desember 2026 masih berjalan; terakhir diperbarui ${AppConstants.currentShortDateLabel}.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}