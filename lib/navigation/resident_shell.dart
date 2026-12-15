import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/responsive/responsive_layout.dart';
import '../features/activities/pages/resident_activities_page.dart';
import '../features/announcements/pages/resident_announcements_page.dart';
import '../features/dashboard/pages/resident_dashboard_page.dart';
import '../features/finance/pages/my_cash_page.dart';
import '../features/patrol/pages/resident_patrol_page.dart';
import '../services/app_store.dart';

class ResidentShell extends StatefulWidget {
  final int initialTabIndex;

  const ResidentShell({super.key, this.initialTabIndex = 0});

  @override
  State<ResidentShell> createState() => _ResidentShellState();
}

class _ResidentShellState extends State<ResidentShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  Widget _buildTabContent() {
    switch (_currentIndex) {
      case 0:
        return ResidentDashboardPage(onNavigateTab: _selectTab);
      case 1:
        return const MyCashPage();
      case 2:
        return const ResidentActivitiesPage();
      case 3:
        return const ResidentAnnouncementsPage();
      case 4:
        return const ResidentPatrolPage();
      default:
        return ResidentDashboardPage(onNavigateTab: _selectTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final residentName =
        store.currentResident?.name ?? store.currentUser?.name ?? 'Budi Santoso';
    final isWide = !ResponsiveBreakpoints.isMobile(context);

    final destinations = const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Beranda',
      ),
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet_rounded),
        label: 'Kas',
      ),
      NavigationDestination(
        icon: Icon(Icons.event_note_outlined),
        selectedIcon: Icon(Icons.event_note_rounded),
        label: 'Kegiatan',
      ),
      NavigationDestination(
        icon: Icon(Icons.campaign_outlined),
        selectedIcon: Icon(Icons.campaign_rounded),
        label: 'Info',
      ),
      NavigationDestination(
        icon: Icon(Icons.shield_outlined),
        selectedIcon: Icon(Icons.shield_rounded),
        label: 'Ronda',
      ),
    ];

    final appBar = AppBar(
      backgroundColor: AppColors.navyDark,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appName,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Halo, $residentName',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: store.logout,
          icon: const Icon(Icons.logout_rounded, size: 18, color: Colors.white),
          label: const Text(
            'Keluar',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBar,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _selectTab,
              backgroundColor: Colors.white,
              indicatorColor: AppColors.tealSoft,
              selectedIconTheme:
                  const IconThemeData(color: AppColors.tealDark),
              selectedLabelTextStyle: const TextStyle(
                color: AppColors.tealDark,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Beranda'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                  label: Text('Kas'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.event_note_outlined),
                  selectedIcon: Icon(Icons.event_note_rounded),
                  label: Text('Kegiatan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.campaign_outlined),
                  selectedIcon: Icon(Icons.campaign_rounded),
                  label: Text('Info'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.shield_outlined),
                  selectedIcon: Icon(Icons.shield_rounded),
                  label: Text('Ronda'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: _buildTabContent(),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: SafeArea(child: _buildTabContent()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tealSoft,
        elevation: 3,
        destinations: destinations,
      ),
    );
  }
}