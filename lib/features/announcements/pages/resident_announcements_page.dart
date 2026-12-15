import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../services/app_store.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/announcement_card.dart';

class ResidentAnnouncementsPage extends StatelessWidget {
  const ResidentAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final announcements = context.watch<AppStore>().announcements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Pengumuman',
            subtitle: 'Informasi resmi pengurus RT untuk seluruh warga',
          ),
          const SizedBox(height: 16),
          ...announcements.map(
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