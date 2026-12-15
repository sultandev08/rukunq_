import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

enum BadgeVariant { success, neutral, danger, warning, info, teal }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
  });

  factory StatusBadge.fromCategory(String category) {
    switch (category.toLowerCase()) {
      case 'penting':
        return StatusBadge(label: category, variant: BadgeVariant.danger);
      case 'kegiatan':
      case 'kerja bakti':
        return StatusBadge(label: category, variant: BadgeVariant.teal);
      case 'keuangan':
      case 'rapat rt':
        return StatusBadge(label: category, variant: BadgeVariant.info);
      case 'sosial':
        return StatusBadge(label: category, variant: BadgeVariant.warning);
      default:
        return StatusBadge(label: category, variant: BadgeVariant.neutral);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      BadgeVariant.success => (AppColors.successSoft, AppColors.success),
      BadgeVariant.danger => (AppColors.dangerSoft, AppColors.danger),
      BadgeVariant.warning => (AppColors.warningSoft, AppColors.warning),
      BadgeVariant.info => (AppColors.infoSoft, AppColors.info),
      BadgeVariant.teal => (AppColors.tealSoft, AppColors.tealDark),
      BadgeVariant.neutral => (
          AppColors.neutralBadgeBg,
          AppColors.neutralBadgeText
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}