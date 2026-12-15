import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/validators.dart';
import '../../../models/patrol_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/patrol_night_card.dart';

class AdminPatrolPage extends StatelessWidget {
  const AdminPatrolPage({super.key});

  void _openAnnounceScheduleChange(BuildContext context, String currentNotice) {
    final formKey = GlobalKey<FormState>();
    final ctrl = TextEditingController(text: currentNotice);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Umumkan Perubahan Jadwal'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: AppTextField(
              label: 'Informasi Perubahan Jadwal',
              controller: ctrl,
              maxLines: 3,
              validator: (v) =>
                  AppValidators.requiredField(v, 'Informasi perubahan jadwal'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context
                  .read<AppStore>()
                  .updatePatrolNoticeAndAnnounce(ctrl.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Perubahan jadwal ronda diumumkan dan tampil di beranda warga.',
                  ),
                ),
              );
            },
            child: const Text('Terbitkan Info'),
          ),
        ],
      ),
    );
  }

  BadgeVariant _variantForStatus(PatrolStatus status) {
    switch (status) {
      case PatrolStatus.completed:
        return BadgeVariant.success;
      case PatrolStatus.tonight:
        return BadgeVariant.warning;
      case PatrolStatus.scheduled:
        return BadgeVariant.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final schedules = store.patrolSchedules;
    final tonight = store.tonightPatrol;

    final weeklyTableCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jadwal Pekan Ini (7–13 Des 2026)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: const [
                DataColumn(label: Text('Hari')),
                DataColumn(label: Text('Tanggal')),
                DataColumn(label: Text('Petugas')),
                DataColumn(label: Text('Status')),
              ],
              rows: schedules.map((s) {
                return DataRow(
                  cells: [
                    DataCell(Text(
                      s.dayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    )),
                    DataCell(Text(s.dateLabel)),
                    DataCell(Text(s.officers.join(', '))),
                    DataCell(
                      StatusBadge(
                        label: s.statusLabel,
                        variant: _variantForStatus(s.status),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );

    final rightSideWidgets = Column(
      children: [
        PatrolNightCard(tonight: tonight),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  StatusBadge(label: 'Info', variant: BadgeVariant.info),
                  SizedBox(width: 8),
                  Text(
                    'Informasi Perubahan Jadwal',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                store.patrolNotice,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Umumkan Perubahan Jadwal',
                expand: true,
                icon: Icons.campaign_outlined,
                onPressed: () =>
                    _openAnnounceScheduleChange(context, store.patrolNotice),
              ),
            ],
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Jadwal Ronda',
            subtitle: 'Pembagian tugas ronda Pos RT 05 • 22.00–04.00',
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Ronda Malam Ini',
                  value: '${tonight.officers.length} petugas',
                  subtitle: '${tonight.dayName}, ${tonight.dateLabel} • 22.00–04.00',
                  icon: Icons.shield_rounded,
                ),
                const MetricCard(
                  title: 'Pekan Ini',
                  value: '7 malam',
                  subtitle: '7–13 Des 2026',
                  icon: Icons.date_range_rounded,
                ),
                const MetricCard(
                  title: 'Petugas Terdaftar',
                  value: '36 warga',
                  subtitle: 'dibagi 6 kelompok',
                  icon: Icons.groups_rounded,
                ),
              ];

              if (constraints.maxWidth < 720) {
                return Column(
                  children: [
                    cards[0],
                    const SizedBox(height: 12),
                    cards[1],
                    const SizedBox(height: 12),
                    cards[2],
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 14),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 14),
                  Expanded(child: cards[2]),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: weeklyTableCard),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: rightSideWidgets),
              ],
            )
          else ...[
            weeklyTableCard,
            const SizedBox(height: 16),
            rightSideWidgets,
          ],
        ],
      ),
    );
  }
}