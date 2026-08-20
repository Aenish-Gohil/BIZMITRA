import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_card.dart';

enum StatCardType { neutral, success, danger, warning, primary }

class StatCard extends StatelessWidget {
  final String title;
  final String amount;
  final String? subtitle;
  final IconData icon;
  final StatCardType type;
  final String? trendText;
  final bool isTrendPositive;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    this.subtitle,
    this.type = StatCardType.primary,
    this.trendText,
    this.isTrendPositive = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = _getThemeColors();

    return AppCard(
      onTap: onTap,
      padding: AppSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: themeColors.background,
                  borderRadius: AppRadius.radiusMd,
                ),
                child: Icon(icon, color: themeColors.primary, size: 20),
              ),
              if (trendText != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isTrendPositive ? AppColors.successSoft : AppColors.errorSoft,
                    borderRadius: AppRadius.radiusFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isTrendPositive ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: isTrendPositive ? AppColors.successDark : AppColors.errorDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trendText!,
                        style: AppTypography.labelSmall.copyWith(
                          color: isTrendPositive ? AppColors.successDark : AppColors.errorDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: AppTypography.statNumberMedium.copyWith(
              color: type == StatCardType.success
                  ? AppColors.successDark
                  : type == StatCardType.danger
                      ? AppColors.errorDark
                      : AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTypography.bodySmall.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  ({Color primary, Color background}) _getThemeColors() {
    switch (type) {
      case StatCardType.primary:
        return (primary: AppColors.primary, background: AppColors.primarySoft);
      case StatCardType.success:
        return (primary: AppColors.success, background: AppColors.successSoft);
      case StatCardType.danger:
        return (primary: AppColors.error, background: AppColors.errorSoft);
      case StatCardType.warning:
        return (primary: AppColors.warning, background: AppColors.warningSoft);
      case StatCardType.neutral:
        return (primary: AppColors.textSecondary, background: AppColors.surfaceVariant);
    }
  }
}
