import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../models/transaction_model.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';

class PaymentRecordedPage extends StatelessWidget {
  final CashTransaction transaction;
  final int updatedCashBalance;
  final VoidCallback onInputAnother;
  final VoidCallback onViewCashBalance;

  const PaymentRecordedPage({
    super.key,
    required this.transaction,
    required this.updatedCashBalance,
    required this.onInputAnother,
    required this.onViewCashBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('Input Pembayaran Kas'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pembayaran Tercatat',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Data iuran dan saldo kas RT otomatis diperbarui.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const StatusBadge(
                        label: 'Lunas',
                        variant: BadgeVariant.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 14),
                  _DetailRow(
                    label: 'Warga',
                    value:
                        '${transaction.residentName ?? '-'} - ${transaction.residentAddress ?? '-'}',
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Nominal',
                    value: CurrencyFormatter.format(transaction.amount),
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Bulan Iuran',
                    value: transaction.monthLabel,
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Saldo Kas Terbaru',
                    value: CurrencyFormatter.format(updatedCashBalance),
                    highlightValue: true,
                  ),
                  const SizedBox(height: 10),
                  const _DetailRow(
                    label: 'Status',
                    value: 'Lunas',
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      AppButton(
                        label: 'Input Pembayaran Lain',
                        onPressed: onInputAnother,
                      ),
                      AppButton(
                        label: 'Lihat Saldo Kas',
                        isOutlined: true,
                        onPressed: onViewCashBalance,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlightValue;

  const _DetailRow({
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color:
                highlightValue ? AppColors.tealDark : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}