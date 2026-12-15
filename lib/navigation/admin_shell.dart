import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/responsive/responsive_layout.dart';
import '../features/activities/pages/activity_calendar_page.dart';
import '../features/announcements/pages/admin_announcements_page.dart';
import '../features/annual_report/pages/annual_report_page.dart';
import '../features/attendance/pages/attendance_page.dart';
import '../features/dashboard/pages/admin_dashboard_page.dart';
import '../features/finance/pages/cash_balance_page.dart';
import '../features/finance/pages/input_payment_page.dart';
import '../features/finance/pages/payment_status_page.dart';
import '../features/finance/pages/transaction_history_page.dart';
import '../features/patrol/pages/admin_patrol_page.dart';
import '../features/residents/pages/residents_page.dart';
import '../services/app_store.dart';

class AdminNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const AdminNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class AdminShell extends StatefulWidget {
  final int initialIndex;

  const AdminShell({super.key, this.initialIndex = 0});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  late int _selectedIndex;

  static const List<AdminNavItem> _menuItems = [
    AdminNavItem(
      label: 'Beranda',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
    ),
    AdminNavItem(
      label: 'Saldo Kas',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    AdminNavItem(
      label: 'Riwayat Transaksi',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    AdminNavItem(
      label: 'Input Pembayaran',
      icon: Icons.add_card_outlined,
      activeIcon: Icons.add_card_rounded,
    ),
    AdminNavItem(
      label: 'Status Pembayaran',
      icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check_rounded,
    ),
    AdminNavItem(
      label: 'Kalender',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    AdminNavItem(
      label: 'Absensi Kegiatan',
      icon: Icons.qr_code_scanner_outlined,
      activeIcon: Icons.qr_code_scanner_rounded,
    ),
    AdminNavItem(
      label: 'Pengumuman',
      icon: Icons.campaign_outlined,
      activeIcon: Icons.campaign_rounded,
    ),
    AdminNavItem(
      label: 'Jadwal Ronda',
      icon: Icons.shield_outlined,
      activeIcon: Icons.shield_rounded,
    ),
    AdminNavItem(
      label: 'Rekap Tahunan',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    AdminNavItem(
      label: 'Data Warga',
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _navigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return AdminDashboardPage(onNavigateTab: _navigateToTab);
      case 1:
        return CashBalancePage(onNavigateTab: _navigateToTab);
      case 2:
        return const TransactionHistoryPage();
      case 3:
        return InputPaymentPage(onNavigateTab: _navigateToTab);
      case 4:
        return PaymentStatusPage(onNavigateTab: _navigateToTab);
      case 5:
        return ActivityCalendarPage(onNavigateTab: _navigateToTab);
      case 6:
        return const AttendancePage();
      case 7:
        return const AdminAnnouncementsPage();
      case 8:
        return const AdminPatrolPage();
      case 9:
        return AnnualReportPage(onNavigateTab: _navigateToTab);
      case 10:
        return const ResidentsPage();
      default:
        return AdminDashboardPage(onNavigateTab: _navigateToTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final store = context.watch<AppStore>();

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            SizedBox(
              width: 256,
              child: _AdminSidebar(
                menuItems: _menuItems,
                selectedIndex: _selectedIndex,
                onSelect: _navigateToTab,
                userName: store.currentUser?.name ?? AppConstants.ketuaRtShortName,
                userRole: store.currentUser?.roleLabel ?? AppConstants.ketuaRtRole,
                userInitials: store.currentUser?.initials ?? 'SR',
                onLogout: store.logout,
              ),
            ),
            Expanded(
              child: SafeArea(
                child: _buildCurrentPage(),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.tealPrimary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.home_work_rounded,
                  size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${AppConstants.appName} • ${_menuItems[_selectedIndex].label}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.navyDark,
        child: SafeArea(
          child: _AdminSidebar(
            menuItems: _menuItems,
            selectedIndex: _selectedIndex,
            onSelect: (idx) {
              Navigator.of(context).pop();
              _navigateToTab(idx);
            },
            userName: store.currentUser?.name ?? AppConstants.ketuaRtShortName,
            userRole: store.currentUser?.roleLabel ?? AppConstants.ketuaRtRole,
            userInitials: store.currentUser?.initials ?? 'SR',
            onLogout: () {
              Navigator.of(context).pop();
              store.logout();
            },
          ),
        ),
      ),
      body: SafeArea(
        child: _buildCurrentPage(),
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  final List<AdminNavItem> menuItems;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String userName;
  final String userRole;
  final String userInitials;
  final VoidCallback onLogout;

  const _AdminSidebar({
    required this.menuItems,
    required this.selectedIndex,
    required this.onSelect,
    required this.userName,
    required this.userRole,
    required this.userInitials,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navyDark,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.tealPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppConstants.rtRegion,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final isSelected = index == selectedIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: isSelected
                        ? AppColors.tealPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? item.activeIcon : item.icon,
                              size: 20,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.78),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.navyLight,
                  child: Text(
                    userInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        userRole,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Keluar',
                  onPressed: onLogout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white70,
                    size: 20,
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