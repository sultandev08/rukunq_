import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/transaction_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/transaction_tile.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  String _selectedMonth = AppConstants.currentMonthLabel;
  String _selectedType = 'Semua';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final filtered = store.transactions.where((tx) {
      final matchesMonth =
          _selectedMonth == 'Semua Bulan' || tx.monthLabel == _selectedMonth;
      final matchesType = _selectedType == 'Semua' ||
          (_selectedType == 'Pemasukan' && tx.isIncome) ||
          (_selectedType == 'Pengeluaran' && !tx.isIncome);
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          tx.description.toLowerCase().contains(q) ||
          tx.referenceNumber.toLowerCase().contains(q);
      return matchesMonth && matchesType && matchesQuery;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Riwayat Transaksi',
            subtitle: 'Seluruh pemasukan dan pengeluaran kas RT',
          ),
          const SizedBox(height: 18),

          // Filter & Search Bar
          AppCard(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final monthFilter = DropdownButtonFormField<String>(
                  initialValue: _selectedMonth,
                  decoration: const InputDecoration(labelText: 'Bulan'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Desember 2026',
                      child: Text('Desember 2026'),
                    ),
                    DropdownMenuItem(
                      value: 'Semua Bulan',
                      child: Text('Semua Bulan'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedMonth = v);
                  },
                );

                final typeFilter = DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration:
                      const InputDecoration(labelText: 'Jenis Transaksi'),
                  items: const [
                    DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                    DropdownMenuItem(
                        value: 'Pemasukan', child: Text('Pemasukan')),
                    DropdownMenuItem(
                        value: 'Pengeluaran', child: Text('Pengeluaran')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                );

                final searchField = TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Cari',
                    hintText: 'Cari keterangan transaksi',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                );

                if (constraints.maxWidth < 720) {
                  return Column(
                    children: [
                      monthFilter,
                      const SizedBox(height: 12),
                      typeFilter,
                      const SizedBox(height: 12),
                      searchField,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(flex: 2, child: monthFilter),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: typeFilter),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: searchField),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Daftar / Tabel Transaksi
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        'Tidak ada transaksi yang sesuai dengan filter.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else if (isMobile)
                  Column(
                    children: List.generate(filtered.length, (i) {
                      return TransactionTile(
                        transaction: filtered[i],
                        showDivider: i < filtered.length - 1,
                      );
                    }),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      headingRowColor:
                          WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Tanggal')),
                        DataColumn(label: Text('Keterangan')),
                        DataColumn(label: Text('Jenis')),
                        DataColumn(label: Text('Jumlah'), numeric: true),
                      ],
                      rows: filtered.map((CashTransaction tx) {
                        return DataRow(
                          cells: [
                            DataCell(Text(DateFormatter.shortDayMonth(tx.date))),
                            DataCell(Text(
                              tx.description,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            )),
                            DataCell(
                              StatusBadge(
                                label:
                                    tx.isIncome ? 'Pemasukan' : 'Pengeluaran',
                                variant: tx.isIncome
                                    ? BadgeVariant.success
                                    : BadgeVariant.danger,
                              ),
                            ),
                            DataCell(
                              Text(
                                CurrencyFormatter.formatSigned(
                                  tx.amount,
                                  isIncome: tx.isIncome,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: tx.isIncome
                                      ? AppColors.success
                                      : AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 14),
                Text(
                  'Menampilkan ${filtered.length} dari ${store.transactions.length} transaksi',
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