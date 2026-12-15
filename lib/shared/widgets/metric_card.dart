import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'app_card.dart';

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color? valueColor;
  final IconData? icon;
  final bool highlight;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    this.valueColor,
    this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: highlight ? AppColors.navyDark : AppColors.surface,
      borderColor: highlight ? AppColors.navyDark : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: highlight
                        ? Colors.white.withValues(alpha: 0.8)
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (icon != null)
                Icon(
                  icon,
                  size: 18,
                  color: highlight ? AppColors.tealSoft : AppColors.tealPrimary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? Colors.white
                  : (valueColor ?? AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: highlight
                  ? Colors.white.withValues(alpha: 0.72)
                  : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}