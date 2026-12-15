import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../models/activity_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';

class ActivityCalendarPage extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const ActivityCalendarPage({super.key, required this.onNavigateTab});

  @override
  State<ActivityCalendarPage> createState() => _ActivityCalendarPageState();
}

class _ActivityCalendarPageState extends State<ActivityCalendarPage> {
  int _selectedDay = 12; // Default 12 Des 2026 (Kerja Bakti Lingkungan)

  void _openAddActivityDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '08.00–10.00 WIB');
    final locCtrl = TextEditingController(text: 'Balai Warga');
    final descCtrl = TextEditingController();
    String category = AppConstants.activityCategories.first;
    int day = _selectedDay;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Kegiatan RT'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Nama Kegiatan',
                          hintText: 'Contoh: Posyandu Balita',
                          controller: titleCtrl,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Nama kegiatan'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          items: AppConstants.activityCategories
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setDialogState(() => category = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tanggal (Desember 2026)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: day,
                          items: List.generate(31, (i) => i + 1)
                              .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Text('$d Desember 2026'),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setDialogState(() => day = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Waktu',
                          controller: timeCtrl,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Waktu'),
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Lokasi',
                          controller: locCtrl,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Lokasi'),
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Deskripsi',
                          hintText: 'Keterangan kegiatan...',
                          controller: descCtrl,
                          maxLines: 2,
                        ),
                      ],
                    ),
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
                    context.read<AppStore>().addActivity(
                          title: titleCtrl.text,
                          category: category,
                          date: DateTime(2026, 12, day),
                          timeRange: timeCtrl.text,
                          location: locCtrl.text,
                          description: descCtrl.text,
                        );
                    setState(() => _selectedDay = day);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Simpan Kegiatan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final decActivities = store.activities
        .where((a) => a.date.year == 2026 && a.date.month == 12)
        .toList();

    RtActivity? selectedActivity;
    for (final a in decActivities) {
      if (a.date.day == _selectedDay) {
        selectedActivity = a;
        break;
      }
    }
    selectedActivity ??= decActivities.isNotEmpty ? decActivities.first : null;

    // Grid Desember 2026 dimulai Senin 30 Nov -> 5 minggu x 7 hari = 35 sel
    const calendarCells = <({int day, bool inMonth})>[
      (day: 30, inMonth: false),
      (day: 1, inMonth: true),
      (day: 2, inMonth: true),
      (day: 3, inMonth: true),
      (day: 4, inMonth: true),
      (day: 5, inMonth: true),
      (day: 6, inMonth: true),
      (day: 7, inMonth: true),
      (day: 8, inMonth: true),
      (day: 9, inMonth: true),
      (day: 10, inMonth: true),
      (day: 11, inMonth: true),
      (day: 12, inMonth: true),
      (day: 13, inMonth: true),
      (day: 14, inMonth: true),
      (day: 15, inMonth: true),
      (day: 16, inMonth: true),
      (day: 17, inMonth: true),
      (day: 18, inMonth: true),
      (day: 19, inMonth: true),
      (day: 20, inMonth: true),
      (day: 21, inMonth: true),
      (day: 22, inMonth: true),
      (day: 23, inMonth: true),
      (day: 24, inMonth: true),
      (day: 25, inMonth: true),
      (day: 26, inMonth: true),
      (day: 27, inMonth: true),
      (day: 28, inMonth: true),
      (day: 29, inMonth: true),
      (day: 30, inMonth: true),
      (day: 31, inMonth: true),
      (day: 1, inMonth: false),
      (day: 2, inMonth: false),
      (day: 3, inMonth: false),
    ];

    final calendarCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              const Text(
                'Desember 2026',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Wrap(
                spacing: 6,
                children: const [
                  StatusBadge(label: 'Kerja Bakti', variant: BadgeVariant.teal),
                  StatusBadge(label: 'Rapat RT', variant: BadgeVariant.info),
                  StatusBadge(label: 'Sosial', variant: BadgeVariant.warning),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: calendarCells.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final cell = calendarCells[index];
              RtActivity? dayEvent;
              if (cell.inMonth) {
                for (final a in decActivities) {
                  if (a.date.day == cell.day) {
                    dayEvent = a;
                    break;
                  }
                }
              }

              final isSelected = cell.inMonth && cell.day == _selectedDay;

              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: cell.inMonth
                    ? () => setState(() => _selectedDay = cell.day)
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.tealSoft
                        : (cell.inMonth ? Colors.white : AppColors.background),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.tealPrimary
                          : AppColors.border,
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${cell.day}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: cell.inMonth
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                        ),
                      ),
                      if (dayEvent != null) ...[
                        const Spacer(),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.tealPrimary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            dayEvent.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );

    final detailCard = AppCard(
      child: selectedActivity == null
          ? const Text('Pilih tanggal pada kalender untuk melihat kegiatan.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detail Kegiatan',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    StatusBadge.fromCategory(selectedActivity.category),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  selectedActivity.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _InfoLine(
                  label: 'Tanggal',
                  value: DateFormatter.fullDate(selectedActivity.date),
                ),
                const SizedBox(height: 8),
                _InfoLine(
                  label: 'Waktu',
                  value: selectedActivity.timeRange,
                ),
                const SizedBox(height: 8),
                _InfoLine(
                  label: 'Lokasi',
                  value: selectedActivity.location,
                ),
                const SizedBox(height: 12),
                Text(
                  selectedActivity.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                AppButton(
                  label: 'Absen Kegiatan',
                  expand: true,
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () => widget.onNavigateTab(6),
                ),
              ],
            ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Kalender Kegiatan',
            subtitle:
                'Jadwal rapat, kerja bakti, dan kegiatan sosial ${AppConstants.rtRegion}',
            trailing: AppButton(
              label: 'Tambah Kegiatan',
              icon: Icons.add_rounded,
              onPressed: () => _openAddActivityDialog(context),
            ),
          ),
          const SizedBox(height: 20),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: calendarCard),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: detailCard),
              ],
            )
          else ...[
            calendarCard,
            const SizedBox(height: 16),
            detailCard,
          ],
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}