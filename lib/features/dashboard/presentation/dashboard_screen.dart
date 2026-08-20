import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/ai_insight_card.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/controllers/notification_controller.dart';
import '../../voice/presentation/voice_assistant_modal.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final notifState = ref.watch(notificationControllerProvider);

    final storeName = authState.business?.businessName ?? 'My Store';
    final category = authState.business?.category ?? 'Kirana / Retail';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Trigger refresh on all dependent providers
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Store Header
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryLight, AppColors.primary],
                        ),
                        borderRadius: AppRadius.radiusMd,
                      ),
                      child: const Center(
                        child: Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storeName,
                            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                category,
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Ask AI Button
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.aiGradientStart.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome, color: AppColors.aiGradientStart, size: 20),
                      ),
                      onPressed: () => context.push('/ai-assistant'),
                    ),
                    // Notification Bell with Badge
                    Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                          onPressed: () => context.push('/notifications'),
                        ),
                        if (notifState.unreadCount > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                              child: Text(
                                '${notifState.unreadCount}',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Voice Quick Trigger Banner
                AppCard(
                  onTap: () => VoiceAssistantModal.show(context),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.mic_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Voice Assistant Active 🎙️',
                              style: AppTypography.titleSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '“Ramesh ne 5 biscuit ₹250 ma vechya”',
                              style: AppTypography.bodySmall.copyWith(
                                color: const Color(0xFFBFDBFE),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 4-Card Financial Metrics Matrix
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: "Today's Sales",
                        amount: CurrencyFormatter.format(summary.todaySales),
                        icon: Icons.trending_up_rounded,
                        type: StatCardType.primary,
                        trendText: '+18%',
                        isTrendPositive: true,
                        onTap: () => context.push('/sales'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: "Today's Profit",
                        amount: CurrencyFormatter.format(summary.todayProfit),
                        icon: Icons.savings_rounded,
                        type: StatCardType.success,
                        trendText: 'Net',
                        isTrendPositive: true,
                        onTap: () => context.push('/analytics'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: "Today's Expenses",
                        amount: CurrencyFormatter.format(summary.todayExpenses),
                        icon: Icons.payments_outlined,
                        type: StatCardType.danger,
                        subtitle: 'Store Bills & Rent',
                        onTap: () => context.push('/expenses'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Pending Khata Dues',
                        amount: CurrencyFormatter.format(summary.pendingDues),
                        icon: Icons.account_balance_wallet_outlined,
                        type: StatCardType.warning,
                        subtitle: 'From customers',
                        onTap: () => context.push('/customers'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Quick Action Buttons
                Text(
                  'Quick Actions',
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildQuickActionButton(
                      context,
                      icon: Icons.add_shopping_cart_rounded,
                      label: 'New Sale',
                      color: AppColors.primary,
                      onTap: () => context.push('/new-sale'),
                    ),
                    _buildQuickActionButton(
                      context,
                      icon: Icons.document_scanner_rounded,
                      label: 'Scan Bill',
                      color: const Color(0xFF0D9488),
                      onTap: () => context.push('/ocr-scanner'),
                    ),
                    _buildQuickActionButton(
                      context,
                      icon: Icons.receipt_long_rounded,
                      label: 'Add Expense',
                      color: AppColors.error,
                      onTap: () => context.push('/expenses'),
                    ),
                    _buildQuickActionButton(
                      context,
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Add Khata',
                      color: AppColors.secondary,
                      onTap: () => context.push('/customers'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // AI Insight Card
                const AIInsightCard(
                  title: 'Smart Business Recommendation',
                  message: 'Your Edible Oils category generated 42% higher revenue this week. Parle-G Gold biscuits are low on stock (4 left).',
                  actionText: 'Restock Products Now',
                ),
                const SizedBox(height: 20),

                // Weekly Sales Trend Mini Chart
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Sales Trend',
                                style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Daily sales performance this week',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                          Text(
                            '+24.5% 📈',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.successDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 140,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 22,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                                    final index = value.toInt();
                                    if (index >= 0 && index < days.length) {
                                      return Text(days[index], style: AppTypography.labelSmall);
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: const [
                                  FlSpot(0, 450),
                                  FlSpot(1, 620),
                                  FlSpot(2, 510),
                                  FlSpot(3, 890),
                                  FlSpot(4, 1150),
                                  FlSpot(5, 1420),
                                  FlSpot(6, 1280),
                                ],
                                isCurved: true,
                                color: AppColors.primary,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primaryLight.withOpacity(0.3),
                                      AppColors.primary.withOpacity(0.0),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Low Stock Warning Section
                if (summary.lowStockAlerts.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Low Stock Alerts (${summary.lowStockCount})',
                        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                      ),
                      InkWell(
                        onTap: () => context.push('/inventory'),
                        child: Text(
                          'View All',
                          style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...summary.lowStockAlerts.map((product) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: AppRadius.radiusMd,
                        border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.warningDark, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Only ${product.currentStock} ${product.unit} remaining (Min: ${product.minStock})',
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.warningDark),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.warningDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => context.push('/inventory'),
                            child: const Text('Add Stock', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],

                // Top Selling Products
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Top Selling Products',
                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                    ),
                    InkWell(
                      onTap: () => context.push('/inventory'),
                      child: Text(
                        'See All',
                        style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...summary.topSellingProducts.map((p) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.radiusMd,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.radiusSm,
                          ),
                          child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: AppTypography.labelLarge),
                              Text(
                                '${p.category} • ${p.currentStock} in stock',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(p.sellingPrice),
                          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.radiusMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: AppRadius.radiusMd,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
