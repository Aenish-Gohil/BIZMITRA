import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_card.dart';

class AIInsightCard extends StatelessWidget {
  final String title;
  final String message;
  final String? actionText;
  final VoidCallback? onAction;
  final IconData icon;

  const AIInsightCard({
    super.key,
    required this.title,
    required this.message,
    this.actionText,
    this.onAction,
    this.icon = Icons.auto_awesome,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      gradient: const LinearGradient(
        colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: const Color(0xFF4338CA), width: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5).withOpacity(0.4),
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.5)),
                ),
                child: Icon(icon, color: const Color(0xFFA5B4FC), size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.aiGradientStart.withOpacity(0.3),
                  borderRadius: AppRadius.radiusFull,
                  border: Border.all(color: AppColors.aiGradientStart.withOpacity(0.6)),
                ),
                child: Text(
                  'AI ADVISOR',
                  style: AppTypography.labelSmall.copyWith(
                    color: const Color(0xFFC7D2FE),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: AppTypography.bodyMedium.copyWith(
              color: const Color(0xFFE0E7FF),
              height: 1.45,
            ),
          ),
          if (actionText != null) ...[
            const SizedBox(height: 14),
            InkWell(
              onTap: onAction,
              borderRadius: AppRadius.radiusSm,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionText!,
                    style: AppTypography.labelLarge.copyWith(
                      color: const Color(0xFF93C5FD),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF93C5FD)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
