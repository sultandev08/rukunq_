import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/transaction_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';

class PaymentSuccessPage extends StatelessWidget {
  final CashTransaction transaction;

  const PaymentSuccessPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final firstName = (transaction.residentName ?? 'Budi').split(' ').first;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('Bukti Pembayaran'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Pembayaran Berhasil',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyFormatter.format(transaction.amount),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.tealDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const StatusBadge(
                        label: 'Lunas',
                        variant: BadgeVariant.success,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Iuran kas ${transaction.monthLabel} sudah tercatat. Terima kasih, Pak $firstName.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Detail Transaksi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ReceiptRow(
                        label: 'Nomor Referensi',
                        value: transaction.referenceNumber,
                      ),
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Tanggal',
                        value: DateFormatter.dateTimeWib(transaction.date),
                      ),
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Warga',
                        value:
                            '${transaction.residentName ?? 'Budi Santoso'} - ${transaction.residentAddress ?? 'Blok A No. 3'}',
                      ),
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Metode',
                        value: transaction.paymentMethod,
                      ),
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Bulan Iuran',
                        value: transaction.monthLabel,
                      ),
                      const SizedBox(height: 8),
                      const _ReceiptRow(
                        label: 'Status',
                        value: 'Lunas',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Saldo Kas RT Terbaru',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(store.currentCashBalance),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sudah termasuk iuran Anda ${CurrencyFormatter.format(transaction.amount)}. Per 10 Des 2026.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Lihat Kas Saya',
                  expand: true,
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.residentShell,
                      (_) => false,
                      arguments: 1, // Tab Kas Saya
                    );
                  },
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Unduh Bukti Pembayaran',
                  isOutlined: true,
                  expand: true,
                  icon: Icons.download_rounded,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Bukti pembayaran ${transaction.referenceNumber} berhasil disiapkan.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}