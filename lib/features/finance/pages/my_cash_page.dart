import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../dashboard/widgets/resident_dues_card.dart';
import '../widgets/transaction_tile.dart';

class MyCashPage extends StatelessWidget {
  const MyCashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final resident = store.currentResident;
    final recentTransactions = store.transactions.take(4).toList();

    final historyMonths = [
      ('Desember 2026', '2026-12'),
      ('November 2026', '2026-11'),
      ('Oktober 2026', '2026-10'),
      ('September 2026', '2026-09'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Kas Saya',
            subtitle:
                'Iuran Anda dan keuangan ${AppConstants.rtRegion} yang terbuka untuk seluruh warga',
          ),
          const SizedBox(height: 16),

          if (resident != null) ...[
            ResidentDuesCard(resident: resident, showPayButton: true),
            const SizedBox(height: 14),

            // Riwayat Iuran Anda
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Iuran Anda',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...historyMonths.map((entry) {
                    final isPaid = resident.isPaidForMonth(entry.$2);
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(
                                AppConstants.monthlyDuesAmount),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge(
                            label: isPaid ? 'Lunas' : 'Belum Dibayar',
                            variant: isPaid
                                ? BadgeVariant.success
                                : BadgeVariant.neutral,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Saldo Kas RT
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo Kas RT',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.format(store.currentCashBalance),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Pemasukan ${CurrencyFormatter.format(store.decemberIncome)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Pengeluaran ${CurrencyFormatter.format(store.decemberExpense)} bulan ini',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Transaksi Terbaru Kas RT
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Transaksi Terbaru',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...List.generate(recentTransactions.length, (i) {
                  return TransactionTile(
                    transaction: recentTransactions[i],
                    showDivider: i < recentTransactions.length - 1,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}