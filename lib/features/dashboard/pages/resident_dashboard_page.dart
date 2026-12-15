import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/resident_dues_card.dart';

class ResidentDashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const ResidentDashboardPage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final resident = store.currentResident;
    final upcoming = store.upcomingActivities.take(2).toList();
    final latestAnnouncement =
        store.announcements.isNotEmpty ? store.announcements.first : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (resident != null) ...[
            ResidentDuesCard(resident: resident, showPayButton: true),
            const SizedBox(height: 14),
          ],

          // Transparansi Saldo Kas RT
          AppCard(
            onTap: () => onNavigateTab(1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Saldo Kas RT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: AppColors.textMuted),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.format(store.currentCashBalance),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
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

          // Ronda Anda
          AppCard(
            onTap: () => onNavigateTab(4),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ronda Anda',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusBadge(
                      label: 'Terjadwal',
                      variant: BadgeVariant.teal,
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Jumat, 11 Des • 22.00–04.00',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pos Ronda RT 05 bersama Pak Hendra Wijaya',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kegiatan Mendatang
          AppCard(
            onTap: () => onNavigateTab(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kegiatan Mendatang',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: AppColors.textMuted),
                  ],
                ),
                const SizedBox(height: 10),
                ...upcoming.map(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${DateFormatter.shortDayMonth(act.date)} • ${act.timeRange.split('–').first} • ${act.location}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Pengumuman Terbaru
          if (latestAnnouncement != null)
            AppCard(
              onTap: () => onNavigateTab(3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pengumuman Terbaru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      StatusBadge.fromCategory(latestAnnouncement.category),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    latestAnnouncement.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    latestAnnouncement.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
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