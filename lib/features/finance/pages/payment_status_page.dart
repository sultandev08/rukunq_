import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/resident_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';

class PaymentStatusPage extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const PaymentStatusPage({super.key, required this.onNavigateTab});

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

class _PaymentStatusPageState extends State<PaymentStatusPage> {
  String _selectedStatus = 'Semua status';
  String _searchQuery = '';
  bool _isSendingReminder = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final paidCount = store.paidResidentsDecember.length;
    final unpaidCount = store.unpaidResidentsDecember.length;
    final totalKk = store.totalHouseholds;

    final filtered = store.residents.where((r) {
      final isPaid = r.isPaidForMonth(AppConstants.currentMonthKey);
      final matchesStatus = _selectedStatus == 'Semua status' ||
          (_selectedStatus == 'Lunas' && isPaid) ||
          (_selectedStatus == 'Belum Bayar' && !isPaid);
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.fullAddress.toLowerCase().contains(q);
      return matchesStatus && matchesSearch;
    }).toList()
      ..sort((a, b) {
        final aPaid = a.isPaidForMonth(AppConstants.currentMonthKey) ? 1 : 0;
        final bPaid = b.isPaidForMonth(AppConstants.currentMonthKey) ? 1 : 0;
        return aPaid.compareTo(bPaid);
      });

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Status Pembayaran',
            subtitle:
                'Pantau iuran kas ${AppConstants.currentMonthLabel} untuk $totalKk KK',
            trailing: AppButton(
              label: 'Input Pembayaran',
              icon: Icons.add_rounded,
              onPressed: () => widget.onNavigateTab(3),
            ),
          ),
          const SizedBox(height: 16),

          // Banner konfirmasi setelah pengingat dikirim (Halaman 31 PDF)
          if (store.reminderSentThisMonth) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pengingat pembayaran sudah dikirim ke ${store.lastReminderCount} warga lewat WhatsApp.',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 3 Kartu Statistik
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Sudah Membayar',
                  value: '$paidCount',
                  subtitle: 'dari $totalKk KK',
                  valueColor: AppColors.success,
                ),
                MetricCard(
                  title: 'Belum Membayar',
                  value: '$unpaidCount',
                  subtitle: 'batas pembayaran 15 Des',
                  valueColor: AppColors.warning,
                ),
                MetricCard(
                  title: 'Terkumpul',
                  value: CurrencyFormatter.format(store.decemberIncome),
                  subtitle:
                      'dari target ${CurrencyFormatter.format(store.decemberDuesTarget)}',
                  valueColor: AppColors.tealDark,
                ),
              ];

              if (constraints.maxWidth < 720) {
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

          const SizedBox(height: 18),

          // Filter & Aksi Pengingat
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    const Text(
                      'Daftar Pembayaran Desember 2026',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppButton(
                      label: store.reminderSentThisMonth
                          ? 'Kirim Ulang Pengingat'
                          : 'Kirim Pengingat ke $unpaidCount Warga',
                      icon: Icons.send_rounded,
                      isLoading: _isSendingReminder,
                      onPressed: unpaidCount == 0
                          ? null
                          : () async {
                              setState(() => _isSendingReminder = true);
                              await store.sendDuesReminderToUnpaid();
                              if (mounted) {
                                setState(() => _isSendingReminder = false);
                              }
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final statusDropdown = DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status Pembayaran',
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'Semua status', child: Text('Semua status')),
                        DropdownMenuItem(
                            value: 'Belum Bayar', child: Text('Belum Bayar')),
                        DropdownMenuItem(value: 'Lunas', child: Text('Lunas')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedStatus = v);
                      },
                    );

                    final searchInput = TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Cari Warga',
                        hintText: 'Cari nama atau alamat...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    );

                    if (constraints.maxWidth < 600) {
                      return Column(
                        children: [
                          statusDropdown,
                          const SizedBox(height: 12),
                          searchInput,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(flex: 2, child: statusDropdown),
                        const SizedBox(width: 12),
                        Expanded(flex: 3, child: searchInput),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                if (isMobile)
                  Column(
                    children: filtered.map((Resident r) {
                      final paid =
                          r.isPaidForMonth(AppConstants.currentMonthKey);
                      final paidDate =
                          r.paidDateForMonth(AppConstants.currentMonthKey);
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${r.fullAddress} • ${CurrencyFormatter.format(AppConstants.monthlyDuesAmount)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (paid && paidDate != null)
                                    Text(
                                      'Dibayar ${DateFormatter.mediumDate(paidDate)}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: paid ? 'Lunas' : 'Belum Bayar',
                              variant: paid
                                  ? BadgeVariant.success
                                  : BadgeVariant.neutral,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      headingRowColor:
                          WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Nama')),
                        DataColumn(label: Text('Alamat')),
                        DataColumn(label: Text('Tagihan'), numeric: true),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Tanggal Bayar')),
                      ],
                      rows: filtered.map((Resident r) {
                        final paid =
                            r.isPaidForMonth(AppConstants.currentMonthKey);
                        final paidDate =
                            r.paidDateForMonth(AppConstants.currentMonthKey);
                        return DataRow(
                          cells: [
                            DataCell(Text(
                              r.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            )),
                            DataCell(Text(r.fullAddress)),
                            DataCell(Text(CurrencyFormatter.format(
                                AppConstants.monthlyDuesAmount))),
                            DataCell(
                              StatusBadge(
                                label: paid ? 'Lunas' : 'Belum Bayar',
                                variant: paid
                                    ? BadgeVariant.success
                                    : BadgeVariant.neutral,
                              ),
                            ),
                            DataCell(Text(
                              paid && paidDate != null
                                  ? DateFormatter.mediumDate(paidDate)
                                  : '-',
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Menampilkan ${filtered.length} dari $totalKk warga',
                  style: const TextStyle(
                    fontSize: 12.5,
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