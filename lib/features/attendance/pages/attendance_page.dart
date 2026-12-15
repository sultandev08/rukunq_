import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/attendance_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../models/activity_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/qr_attendance_card.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String _selectedActivityId = 'act-past-01';
  bool _isEditMode = false;

  final _inlineFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _houseController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _houseController.dispose();
    super.dispose();
  }

  Future<void> _addAttendee() async {
    if (!(_inlineFormKey.currentState?.validate() ?? false)) return;
    await context.read<AppStore>().addAttendance(
          activityId: _selectedActivityId,
          residentName: _nameController.text,
          houseAddress: _houseController.text,
        );
    _nameController.clear();
    _houseController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final filteredActivities = store.activities
        .where((a) =>
            a.id == 'act-past-01' ||
            a.id == 'act-past-02' ||
            a.id == 'act-past-03' ||
            a.id == 'act-02')
        .toList();

    final selectableActivities =
        filteredActivities.isNotEmpty ? filteredActivities : store.activities;

    if (selectableActivities.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentActivity = selectableActivities.firstWhere(
      (a) => a.id == _selectedActivityId,
      orElse: () => selectableActivities.first,
    );

    final presentCount = store.presentCountForActivity(currentActivity.id);
    final absentCount = store.absentCountForActivity(currentActivity.id);
    final totalWarga = store.totalHouseholds;
    final attendanceList = store.attendancesForActivity(currentActivity.id);

    final attendanceListCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Kehadiran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              AppButton(
                label: _isEditMode ? 'Selesai' : 'Edit',
                isOutlined: !_isEditMode,
                icon: _isEditMode ? Icons.check_rounded : Icons.edit_outlined,
                onPressed: () => setState(() => _isEditMode = !_isEditMode),
              ),
            ],
          ),
          if (_isEditMode) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Form(
                key: _inlineFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama warga',
                              hintText: 'Masukkan nama',
                            ),
                            validator: (v) =>
                                AppValidators.requiredField(v, 'Nama warga'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _houseController,
                            decoration: const InputDecoration(
                              labelText: 'Nomor rumah',
                              hintText: 'Contoh: Blok C No. 2',
                            ),
                            validator: (v) =>
                                AppValidators.requiredField(v, 'Nomor rumah'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: '+ Tambah',
                        onPressed: _addAttendee,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: [
                const DataColumn(label: Text('Nama')),
                const DataColumn(label: Text('Nomor Rumah')),
                const DataColumn(label: Text('Status')),
                const DataColumn(label: Text('Waktu Absen')),
                if (_isEditMode) const DataColumn(label: Text('Hapus')),
              ],
              rows: attendanceList.map((rec) {
                return DataRow(
                  cells: [
                    DataCell(Text(
                      rec.residentName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    )),
                    DataCell(Text(rec.houseAddress)),
                    const DataCell(
                      StatusBadge(
                        label: 'Hadir',
                        variant: BadgeVariant.success,
                      ),
                    ),
                    DataCell(Text(rec.checkInTime)),
                    if (_isEditMode)
                      DataCell(
                        IconButton(
                          tooltip: 'Hapus kehadiran',
                          onPressed: () => store.removeAttendance(rec.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.danger,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Menampilkan ${attendanceList.length} dari $presentCount warga yang hadir',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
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
            title: 'Absensi Kegiatan',
            subtitle: _isEditMode
                ? 'Mode edit • ${currentActivity.title.replaceAll(' (Nov)', '')} • ${DateFormatter.mediumDate(currentActivity.date)} • ${currentActivity.location}'
                : '${currentActivity.title.replaceAll(' (Nov)', '')} • ${DateFormatter.mediumDate(currentActivity.date)} • ${currentActivity.location}',
          ),
          const SizedBox(height: 18),

          // Pemilih Kegiatan
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: selectableActivities.map((RtActivity act) {
                final selected = act.id == currentActivity.id;
                return ChoiceChip(
                  label: Text(
                    '${act.title.replaceAll(' (Nov)', '')} (${DateFormatter.shortDayMonth(act.date)})',
                  ),
                  selected: selected,
                  selectedColor: AppColors.tealSoft,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.tealDark : AppColors.textPrimary,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedActivityId = act.id;
                      _isEditMode = false;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Kartu Hadir & Tidak Hadir
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: 'Hadir',
                  value: '$presentCount',
                  subtitle: 'dari $totalWarga warga',
                  valueColor: AppColors.success,
                  icon: Icons.how_to_reg_rounded,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: 'Tidak Hadir',
                  value: '$absentCount',
                  subtitle: 'dari $totalWarga warga',
                  valueColor: AppColors.textSecondary,
                  icon: Icons.person_off_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: attendanceListCard),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: QrAttendanceCard(activity: currentActivity),
                ),
              ],
            )
          else ...[
            attendanceListCard,
            const SizedBox(height: 16),
            QrAttendanceCard(activity: currentActivity),
          ],
        ],
      ),
    );
  }
}