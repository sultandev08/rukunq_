import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/patrol_model.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';

class PatrolNightCard extends StatelessWidget {
  final PatrolSchedule tonight;

  const PatrolNightCard({super.key, required this.tonight});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ronda Malam Ini',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${tonight.dayName}, ${tonight.dateLabel} • 22.00–04.00 • Pos Ronda RT 05',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          ...tonight.officers.map(
            (officer) => Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    officer,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
    );
  }
}