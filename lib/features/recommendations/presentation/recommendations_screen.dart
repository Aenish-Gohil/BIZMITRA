import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/recommendations_controller.dart';
import '../models/recommendation_model.dart';

class RecommendationsScreen extends ConsumerWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendations = ref.watch(aiRecommendationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('AI Recommendations', style: AppTypography.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Proactive AI Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF3730A3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.radiusLg,
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.aiGradientStart.withOpacity(0.4),
                      borderRadius: AppRadius.radiusMd,
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BizMitra AI Business Insights',
                          style: AppTypography.titleSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${recommendations.length} actionable suggestions to grow store profits & recover dues.',
                          style: AppTypography.bodySmall.copyWith(color: const Color(0xFFC7D2FE)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Active Recommendations',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),

            ...recommendations.map((rec) {
              final isHigh = rec.priority == RecommendationPriority.high;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  border: Border.all(
                    color: isHigh ? AppColors.error.withOpacity(0.4) : AppColors.border,
                    width: isHigh ? 1.5 : 1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isHigh ? AppColors.errorSoft : AppColors.primarySoft,
                              borderRadius: AppRadius.radiusSm,
                            ),
                            child: Icon(
                              isHigh ? Icons.warning_amber_rounded : Icons.lightbulb_outline_rounded,
                              color: isHigh ? AppColors.error : AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              rec.title,
                              style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (isHigh)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.errorSoft,
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: Text(
                                'URGENT',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.errorDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        rec.description,
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.45),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isHigh ? AppColors.error : AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusSm),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text(rec.actionText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        onPressed: () {
                          if (rec.actionRoute != null) {
                            context.push(rec.actionRoute!);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Action "${rec.actionText}" triggered! ✅')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
