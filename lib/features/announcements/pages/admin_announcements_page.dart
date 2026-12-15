import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/announcement_card.dart';
import 'create_announcement_page.dart';

class AdminAnnouncementsPage extends StatelessWidget {
  const AdminAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Pengumuman',
            subtitle: 'Informasi resmi pengurus RT untuk seluruh warga',
            trailing: AppButton(
              label: 'Buat Pengumuman',
              icon: Icons.add_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateAnnouncementPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Riwayat Pengumuman',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...store.announcements.map(
            (ann) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnnouncementCard(announcement: ann),
            ),
          ),
        ],
      ),
    );
  }
}