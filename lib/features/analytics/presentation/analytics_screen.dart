import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/stat_card.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../sales/controllers/sales_controller.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedFilterIndex = 1; // 0: Today, 1: This Week, 2: This Month

  @override
  Widget build(BuildContext context) {
    final salesState = ref.watch(salesControllerProvider);
    final expenseState = ref.watch(expenseControllerProvider);
    final summary = ref.watch(dashboardSummaryProvider);

    final totalSales = salesState.totalSalesAmount;
    final totalExpenses = expenseState.totalExpensesAmount;
    final netProfit = totalSales - totalExpenses;
    final profitMarginPercent = totalSales > 0 ? (netProfit / totalSales) * 100 : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Business Analytics', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Export PDF Report',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Financial summary report generated! 📄')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time filter tabs
            Row(
              children: ['Today', 'This Week', 'This Month'].asMap().entries.map((e) {
                final isSelected = _selectedFilterIndex == e.key;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Center(child: Text(e.value)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: AppTypography.labelSmall.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
                      onSelected: (_) => setState(() => _selectedFilterIndex = e.key),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Top 3 Financial KPI Cards
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Revenue',
                    amount: CurrencyFormatter.format(totalSales),
                    icon: Icons.trending_up_rounded,
                    type: StatCardType.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Net Profit',
                    amount: CurrencyFormatter.format(netProfit),
                    icon: Icons.savings_rounded,
                    type: StatCardType.success,
                    subtitle: '${profitMarginPercent.toStringAsFixed(1)}% Margin',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Bar Comparison Chart (Sales vs Expenses)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue vs Expense Breakdown',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('Daily comparison across past 7 days', style: AppTypography.bodySmall),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, _) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                final idx = val.toInt();
                                if (idx >= 0 && idx < days.length) {
                                  return Text(days[idx], style: AppTypography.labelSmall);
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          _makeBarGroup(0, 450, 120),
                          _makeBarGroup(1, 620, 350),
                          _makeBarGroup(2, 510, 80),
                          _makeBarGroup(3, 890, 400),
                          _makeBarGroup(4, 1150, 600),
                          _makeBarGroup(5, 1420, 250),
                          _makeBarGroup(6, 1280, 1450),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLegend(AppColors.primary, 'Sales Revenue'),
                      const SizedBox(width: 20),
                      _buildLegend(AppColors.error, 'Expenses'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Category Contribution Breakdown
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category Revenue Share',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryProgress('Dairy & Milk', 0.38, '₹5,778', AppColors.primary),
                  const SizedBox(height: 12),
                  _buildCategoryProgress('Edible Oils', 0.28, '₹4,250', const Color(0xFF0D9488)),
                  const SizedBox(height: 12),
                  _buildCategoryProgress('Biscuits & Snacks', 0.20, '₹3,040', AppColors.secondary),
                  const SizedBox(height: 12),
                  _buildCategoryProgress('Grocery & Spices', 0.14, '₹2,120', AppColors.warningDark),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double sales, double expenses) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: sales, color: AppColors.primary, width: 8, borderRadius: AppRadius.radiusXs),
        BarChartRodData(toY: expenses, color: AppColors.error, width: 8, borderRadius: AppRadius.radiusXs),
      ],
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }

  Widget _buildCategoryProgress(String name, double percent, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: AppTypography.labelMedium),
            Text(amount, style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: percent,
          backgroundColor: AppColors.surfaceVariant,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          borderRadius: AppRadius.radiusFull,
          minHeight: 6,
        ),
      ],
    );
  }
}
