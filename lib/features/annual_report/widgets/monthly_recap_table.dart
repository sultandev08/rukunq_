import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../models/monthly_recap_model.dart';

class MonthlyRecapTable extends StatelessWidget {
  final List<MonthlyRecap> recaps;

  const MonthlyRecapTable({super.key, required this.recaps});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.background),
        columns: const [
          DataColumn(label: Text('Bulan')),
          DataColumn(label: Text('Saldo Awal'), numeric: true),
          DataColumn(label: Text('Pemasukan'), numeric: true),
          DataColumn(label: Text('Pengeluaran'), numeric: true),
          DataColumn(label: Text('Saldo Akhir'), numeric: true),
          DataColumn(label: Text('Iuran Lunas')),
        ],
        rows: recaps.map((m) {
          return DataRow(
            cells: [
              DataCell(Text(
                m.monthName,
                style: TextStyle(
                  fontWeight: m.isOngoing ? FontWeight.w700 : FontWeight.w600,
                ),
              )),
              DataCell(Text(CurrencyFormatter.format(m.openingBalance))),
              DataCell(Text(
                CurrencyFormatter.format(m.income),
                style: const TextStyle(color: AppColors.success),
              )),
              DataCell(Text(
                CurrencyFormatter.format(m.expense),
                style: const TextStyle(color: AppColors.danger),
              )),
              DataCell(Text(
                CurrencyFormatter.format(m.closingBalance),
                style: const TextStyle(fontWeight: FontWeight.w700),
              )),
              DataCell(Text('${m.paidHouseholds} dari ${m.totalHouseholds} KK')),
            ],
          );
        }).toList(),
      ),
    );
  }
}