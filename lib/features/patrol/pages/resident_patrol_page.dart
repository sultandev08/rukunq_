import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/patrol_night_card.dart';

class ResidentPatrolPage extends StatelessWidget {
  const ResidentPatrolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final tonight = store.tonightPatrol;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Jadwal Ronda',
            subtitle: 'Giliran ronda warga di Pos Ronda RT 05',
          ),
          const SizedBox(height: 16),

          // Giliran Ronda Anda
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Giliran Ronda Anda',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    StatusBadge(
                      label: 'Terjadwal',
                      variant: BadgeVariant.teal,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Jumat, 11 Desember 2026',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '22.00–04.00 • Pos Ronda RT 05',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bersama Pak Hendra Wijaya',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Ronda Malam Ini
          PatrolNightCard(tonight: tonight),
          const SizedBox(height: 16),

          // Informasi Perubahan Jadwal
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    StatusBadge(label: 'Info', variant: BadgeVariant.info),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Perubahan jadwal ronda minggu ketiga',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  store.patrolNotice,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pengurus RT • 30 Nov 2026',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}