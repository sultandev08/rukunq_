import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../models/resident_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/resident_list_item.dart';
import 'add_resident_page.dart';

class ResidentsPage extends StatefulWidget {
  const ResidentsPage({super.key});

  @override
  State<ResidentsPage> createState() => _ResidentsPageState();
}

class _ResidentsPageState extends State<ResidentsPage> {
  String _selectedBlock = 'Semua blok';
  String _selectedDuesStatus = 'Semua status';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final totalKk = store.totalHouseholds;
    final totalJiwa = store.totalPopulation;
    final activeAccounts = store.activeAccountsCount;
    final inactiveAccounts = totalKk - activeAccounts;
    final avgJiwa =
        store.averageMembersPerHousehold.toStringAsFixed(1).replaceAll('.', ',');

    final filtered = store.residents.where((Resident r) {
      final matchesBlock =
          _selectedBlock == 'Semua blok' || r.block == _selectedBlock;
      final isPaid = r.isPaidForMonth(AppConstants.currentMonthKey);
      final matchesStatus = _selectedDuesStatus == 'Semua status' ||
          (_selectedDuesStatus == 'Lunas' && isPaid) ||
          (_selectedDuesStatus == 'Belum Bayar' && !isPaid);
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.fullAddress.toLowerCase().contains(q) ||
          r.phone.toLowerCase().contains(q);
      return matchesBlock && matchesStatus && matchesSearch;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Data Warga',
            subtitle: 'Daftar kepala keluarga ${AppConstants.rtRegion}',
            trailing: AppButton(
              label: 'Tambah Warga',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddResidentPage()),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // 3 Kartu Statistik Warga
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                MetricCard(
                  title: 'Kepala Keluarga',
                  value: '$totalKk',
                  subtitle: 'terdaftar di RT 05',
                  icon: Icons.home_rounded,
                ),
                MetricCard(
                  title: 'Total Jiwa',
                  value: '$totalJiwa',
                  subtitle: 'rata-rata $avgJiwa per KK',
                  icon: Icons.groups_rounded,
                ),
                MetricCard(
                  title: 'Akun Aktif',
                  value: '$activeAccounts',
                  subtitle: '$inactiveAccounts KK belum pernah masuk',
                  valueColor: AppColors.tealDark,
                  icon: Icons.verified_user_rounded,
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
          const SizedBox(height: 18),

          // Filter & Tabel Daftar Warga
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daftar Warga',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final blockDropdown = DropdownButtonFormField<String>(
                      initialValue: _selectedBlock,
                      decoration: const InputDecoration(labelText: 'Blok'),
                      items: [
                        const DropdownMenuItem(
                            value: 'Semua blok', child: Text('Semua blok')),
                        ...AppConstants.availableBlocks.map(
                          (b) => DropdownMenuItem(value: b, child: Text(b)),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedBlock = v);
                      },
                    );

                    final statusDropdown = DropdownButtonFormField<String>(
                      initialValue: _selectedDuesStatus,
                      decoration:
                          const InputDecoration(labelText: 'Status Iuran'),
                      items: const [
                        DropdownMenuItem(
                            value: 'Semua status', child: Text('Semua status')),
                        DropdownMenuItem(value: 'Lunas', child: Text('Lunas')),
                        DropdownMenuItem(
                            value: 'Belum Bayar', child: Text('Belum Bayar')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedDuesStatus = v);
                      },
                    );

                    final searchField = TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Cari Warga',
                        hintText: 'Cari nama, alamat, atau nomor HP...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    );

                    if (constraints.maxWidth < 720) {
                      return Column(
                        children: [
                          blockDropdown,
                          const SizedBox(height: 12),
                          statusDropdown,
                          const SizedBox(height: 12),
                          searchField,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(flex: 2, child: blockDropdown),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: statusDropdown),
                        const SizedBox(width: 12),
                        Expanded(flex: 3, child: searchField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                if (isMobile)
                  Column(
                    children: filtered
                        .map((r) => ResidentListItem(resident: r))
                        .toList(),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      headingRowColor:
                          WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Nama')),
                        DataColumn(label: Text('Alamat')),
                        DataColumn(label: Text('Nomor HP')),
                        DataColumn(label: Text('Anggota')),
                        DataColumn(label: Text('Iuran Desember')),
                      ],
                      rows: filtered.map((Resident r) {
                        final paid =
                            r.isPaidForMonth(AppConstants.currentMonthKey);
                        return DataRow(
                          cells: [
                            DataCell(Text(
                              r.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            )),
                            DataCell(Text(r.fullAddress)),
                            DataCell(Text(r.phone)),
                            DataCell(Text('${r.familyMembers} orang')),
                            DataCell(
                              StatusBadge(
                                label: paid ? 'Lunas' : 'Belum Bayar',
                                variant: paid
                                    ? BadgeVariant.success
                                    : BadgeVariant.neutral,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Menampilkan ${filtered.length} dari $totalKk warga',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}