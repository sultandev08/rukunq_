import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';

class AdminDashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const AdminDashboardPage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final paidCount = store.paidResidentsDecember.length;
    final totalKk = store.totalHouseholds;
    final unpaidList = store.unpaidResidentsDecember;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Beranda',
            subtitle:
                '${AppConstants.currentDateLabel} • ${AppConstants.rtRegion}',
          ),
          const SizedBox(height: 20),

          // 3 Kartu Ringkasan Keuangan
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Total Saldo Kas',
                  value: CurrencyFormatter.format(store.currentCashBalance),
                  subtitle: 'Per ${AppConstants.currentShortDateLabel}',
                  icon: Icons.account_balance_wallet_rounded,
                  highlight: true,
                ),
                MetricCard(
                  title: 'Pemasukan Desember',
                  value: CurrencyFormatter.format(store.decemberIncome),
                  subtitle: '$paidCount iuran warga',
                  valueColor: AppColors.success,
                  icon: Icons.arrow_downward_rounded,
                ),
                MetricCard(
                  title: 'Pengeluaran Desember',
                  value: CurrencyFormatter.format(store.decemberExpense),
                  subtitle: 'Kebersihan dan listrik pos ronda',
                  valueColor: AppColors.danger,
                  icon: Icons.arrow_upward_rounded,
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

          // Konten Utama: Kiri (Pembayaran Kas Desember) & Kanan (Pengumuman, Kegiatan, Ronda)
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: _UnpaidDuesSummaryCard(
                    paidCount: paidCount,
                    totalKk: totalKk,
                    unpaidList: unpaidList,
                    onSendReminder: () async {
                      final res = await store.sendDuesReminderToUnpaid();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(res.message)),
                      );
                    },
                    onOpenPaymentStatus: () => onNavigateTab(4),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 5,
                  child: _RightColumnWidgets(onNavigateTab: onNavigateTab),
                ),
              ],
            )
          else ...[
            _UnpaidDuesSummaryCard(
              paidCount: paidCount,
              totalKk: totalKk,
              unpaidList: unpaidList,
              onSendReminder: () async {
                final res = await store.sendDuesReminderToUnpaid();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.message)),
                );
              },
              onOpenPaymentStatus: () => onNavigateTab(4),
            ),
            const SizedBox(height: 16),
            _RightColumnWidgets(onNavigateTab: onNavigateTab),
          ],
        ],
      ),
    );
  }
}

class _UnpaidDuesSummaryCard extends StatelessWidget {
  final int paidCount;
  final int totalKk;
  final List unpaidList;
  final VoidCallback onSendReminder;
  final VoidCallback onOpenPaymentStatus;

  const _UnpaidDuesSummaryCard({
    required this.paidCount,
    required this.totalKk,
    required this.unpaidList,
    required this.onSendReminder,
    required this.onOpenPaymentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final preview = unpaidList.take(4).toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pembayaran Kas Desember',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$paidCount dari $totalKk KK sudah membayar',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              StatusBadge(
                label: '${unpaidList.length} belum • batas 15 Des',
                variant: BadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          ...preview.map((resident) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resident.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          resident.fullAddress,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(AppConstants.monthlyDuesAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const StatusBadge(
                    label: 'Belum Bayar',
                    variant: BadgeVariant.neutral,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              AppButton(
                label: 'Kirim Pengingat ke ${unpaidList.length} Warga',
                icon: Icons.send_rounded,
                onPressed: unpaidList.isEmpty ? null : onSendReminder,
              ),
              AppButton(
                label: 'Lihat Semua',
                isOutlined: true,
                onPressed: onOpenPaymentStatus,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RightColumnWidgets extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const _RightColumnWidgets({required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final latestAnnouncements = store.announcements.take(2).toList();
    final upcoming = store.upcomingActivities.take(3).toList();
    final tonight = store.tonightPatrol;

    return Column(
      children: [
        // Pengumuman Terbaru
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengumuman Terbaru',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab(7),
                    child: const Text('Kelola'),
                  ),
                ],
              ),
              ...latestAnnouncements.map((ann) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge.fromCategory(ann.category),
                          const SizedBox(width: 8),
                          Text(
                            '${ann.author} • ${DateFormatter.mediumDate(ann.createdAt)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ann.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Kegiatan Terdekat
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kegiatan Terdekat',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab(5),
                    child: const Text('Kalender'),
                  ),
                ],
              ),
              ...upcoming.map((act) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              act.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${DateFormatter.shortDayMonth(act.date)} • ${act.timeRange.split('–').first} • ${act.location}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge.fromCategory(act.category),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Ronda Malam Ini
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ronda Malam Ini',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab(8),
                    child: const Text('Jadwal'),
                  ),
                ],
              ),
              Text(
                '${tonight.dayName}, ${tonight.dateLabel} • 22.00–04.00 • Pos Ronda RT 05',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              ...tonight.officers.map(
                (officer) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        officer,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
                        ),
                      ),
                      const StatusBadge(
                        label: 'Terjadwal',
                        variant: BadgeVariant.teal,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}