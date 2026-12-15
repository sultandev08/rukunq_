import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/activity_card.dart';

class ResidentActivitiesPage extends StatelessWidget {
  const ResidentActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final resident = store.currentResident;
    final upcoming = store.upcomingActivities;
    final nearest = upcoming.isNotEmpty ? upcoming.first : null;

    final pastActivities = store.activities
        .where((a) => a.date.isBefore(DateTime(2026, 12, 10)))
        .take(2)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Kegiatan',
            subtitle:
                'Jadwal rapat, kerja bakti, dan kegiatan sosial ${AppConstants.rtRegion}',
          ),
          const SizedBox(height: 16),

          if (nearest != null) ...[
            const Text(
              'Kegiatan Terdekat',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ActivityCard(
              activity: nearest,
              trailingAction: resident == null
                  ? null
                  : Builder(
                      builder: (context) {
                        final alreadyCheckedIn =
                            store.hasResidentAttended(nearest.id, resident.id);
                        return AppButton(
                          label: alreadyCheckedIn
                              ? 'Sudah Absen Hadir'
                              : 'Konfirmasi Hadir / Scan QR',
                          icon: alreadyCheckedIn
                              ? Icons.check_circle_rounded
                              : Icons.qr_code_scanner_rounded,
                          isOutlined: alreadyCheckedIn,
                          expand: true,
                          onPressed: alreadyCheckedIn
                              ? null
                              : () {
                                  store.addAttendance(
                                    activityId: nearest.id,
                                    residentId: resident.id,
                                    residentName: resident.name,
                                    houseAddress: resident.fullAddress,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Kehadiran Anda pada ${nearest.title} berhasil dicatat.',
                                      ),
                                    ),
                                  );
                                },
                        );
                      },
                    ),
            ),
            const SizedBox(height: 18),
          ],

          // Kegiatan Mendatang
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kegiatan Mendatang',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ...upcoming.map((act) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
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
                                act.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${DateFormatter.shortDayMonth(act.date)} • ${act.timeRange.split('–').first} • ${act.location}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge.fromCategory(act.category),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kehadiran Anda
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kehadiran Anda',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ...pastActivities.map((act) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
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
                                act.title.replaceAll(' (Nov)', ''),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${DateFormatter.mediumDate(act.date)} • ${act.location}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusBadge(
                          label: 'Hadir',
                          variant: BadgeVariant.success,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}