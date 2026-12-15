import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/resident_model.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';

class ResidentDuesCard extends StatelessWidget {
  final Resident resident;
  final bool showPayButton;

  const ResidentDuesCard({
    super.key,
    required this.resident,
    this.showPayButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = resident.isPaidForMonth(AppConstants.currentMonthKey);
    final paidDate = resident.paidDateForMonth(AppConstants.currentMonthKey);
    final method =
        resident.paymentMethodForMonth(AppConstants.currentMonthKey) ?? 'QRIS';
    final firstName = resident.name.split(' ').first;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kas Desember 2026',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StatusBadge(
                label: isPaid ? 'Lunas' : 'Belum Dibayar',
                variant: isPaid ? BadgeVariant.success : BadgeVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            CurrencyFormatter.format(AppConstants.monthlyDuesAmount),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isPaid
                ? 'Dibayar ${paidDate != null ? DateFormatter.mediumDate(paidDate) : '10 Desember 2026'} lewat $method. Terima kasih, Pak $firstName.'
                : 'Batas pembayaran 15 Desember. Bayar lewat aplikasi atau ke bendahara RT 05.',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          if (!isPaid && showPayButton) ...[
            AppButton(
              label: 'Bayar Iuran',
              expand: true,
              icon: Icons.payment_rounded,
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.residentPayDues),
            ),
            const SizedBox(height: 10),
          ],
          AppButton(
            label: 'Hubungi Pengurus RT',
            isOutlined: true,
            expand: true,
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.contactAdmin),
          ),
        ],
      ),
    );
  }
}