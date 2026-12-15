import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/resident_model.dart';
import '../../../shared/widgets/status_badge.dart';

class ResidentListItem extends StatelessWidget {
  final Resident resident;

  const ResidentListItem({super.key, required this.resident});

  @override
  Widget build(BuildContext context) {
    final isPaid = resident.isPaidForMonth(AppConstants.currentMonthKey);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.tealSoft,
            child: Text(
              resident.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: AppColors.tealDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${resident.fullAddress} • ${resident.phone}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Anggota: ${resident.familyMembers} orang',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: isPaid ? 'Lunas' : 'Belum Bayar',
            variant: isPaid ? BadgeVariant.success : BadgeVariant.neutral,
          ),
        ],
      ),
    );
  }
}