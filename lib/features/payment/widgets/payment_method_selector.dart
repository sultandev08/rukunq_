import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

enum DuesPaymentMethod { atmCard, eBank, eWallet, qris }

class PaymentMethodSelector extends StatelessWidget {
  final DuesPaymentMethod selectedMethod;
  final ValueChanged<DuesPaymentMethod> onSelect;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      (
        DuesPaymentMethod.atmCard,
        'Kartu ATM',
        'Kartu debit semua bank',
        Icons.credit_card_rounded,
      ),
      (
        DuesPaymentMethod.eBank,
        'E-Bank',
        'Transfer lewat internet atau mobile banking',
        Icons.account_balance_rounded,
      ),
      (
        DuesPaymentMethod.eWallet,
        'E-Wallet',
        'GoPay, OVO, DANA, ShopeePay',
        Icons.account_balance_wallet_rounded,
      ),
      (
        DuesPaymentMethod.qris,
        'QRIS',
        'Pindai satu kode untuk semua aplikasi',
        Icons.qr_code_2_rounded,
      ),
    ];

    return Column(
      children: options.map((opt) {
        final isSelected = opt.$1 == selectedMethod;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelect(opt.$1),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.tealSoft : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected ? AppColors.tealPrimary : AppColors.border,
                  width: isSelected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.tealPrimary
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      opt.$4,
                      color: isSelected ? Colors.white : AppColors.navyDark,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          opt.$2,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opt.$3,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected
                        ? AppColors.tealPrimary
                        : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}