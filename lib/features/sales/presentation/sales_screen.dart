import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/sales_controller.dart';
import '../models/sale_model.dart';
import 'sale_detail_sheet.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesState = ref.watch(salesControllerProvider);
    final salesList = salesState.filteredSales;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Sales & Billing', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => context.push('/analytics'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('New Sale', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => context.push('/new-sale'),
      ),
      body: Column(
        children: [
          // Search & Filter Header Strip
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: AppColors.surface,
            child: Column(
              children: [
                // Search Input
                TextField(
                  onChanged: (val) => ref.read(salesControllerProvider.notifier).setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search invoice #, customer, or product...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.radiusFull,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Date Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildDateChip(ref, 'All Time', SalesDateFilter.all, salesState.dateFilter),
                      const SizedBox(width: 8),
                      _buildDateChip(ref, 'Today', SalesDateFilter.today, salesState.dateFilter),
                      const SizedBox(width: 8),
                      _buildDateChip(ref, 'This Week', SalesDateFilter.thisWeek, salesState.dateFilter),
                      const SizedBox(width: 8),
                      _buildDateChip(ref, 'This Month', SalesDateFilter.thisMonth, salesState.dateFilter),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Overview banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.primarySoft,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${salesList.length} Transactions',
                  style: AppTypography.labelMedium.copyWith(color: AppColors.primaryDark),
                ),
                Text(
                  'Total: ${CurrencyFormatter.format(salesList.fold(0.0, (sum, s) => sum + s.total))}',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          // Sales List
          Expanded(
            child: salesState.isLoading
                ? const LoadingView(message: 'Loading sales history...')
                : salesList.isEmpty
                    ? EmptyState(
                        title: 'No sales found',
                        description: 'Record your first sale using voice assistant or tap "New Sale" below.',
                        icon: Icons.receipt_long_outlined,
                        actionText: 'Record First Sale',
                        onAction: () => context.push('/new-sale'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: salesList.length,
                        itemBuilder: (context, index) {
                          final sale = salesList[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: AppCard(
                              onTap: () => SaleDetailSheet.show(context, sale),
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  // Leading Payment Icon
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: sale.isCredit
                                          ? AppColors.warningSoft
                                          : AppColors.successSoft,
                                      borderRadius: AppRadius.radiusMd,
                                    ),
                                    child: Icon(
                                      sale.isCredit
                                          ? Icons.account_balance_wallet_outlined
                                          : (sale.paymentMethod == PaymentMethod.upi
                                              ? Icons.qr_code_rounded
                                              : Icons.payments_outlined),
                                      color: sale.isCredit
                                          ? AppColors.warningDark
                                          : AppColors.successDark,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Invoice info & Items preview
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              sale.invoiceNumber,
                                              style: AppTypography.titleSmall.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: sale.isCredit ? AppColors.warningSoft : AppColors.surfaceVariant,
                                                borderRadius: AppRadius.radiusSm,
                                              ),
                                              child: Text(
                                                sale.paymentMethod.displayName,
                                                style: AppTypography.labelSmall.copyWith(
                                                  color: sale.isCredit ? AppColors.warningDark : AppColors.textSecondary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          sale.customerName ?? 'Walk-in Customer',
                                          style: AppTypography.bodySmall.copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${DateFormatter.formatDisplayDate(sale.date)} • ${sale.totalItemCount} items',
                                          style: AppTypography.bodySmall.copyWith(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Amount
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(sale.total),
                                        style: AppTypography.statNumberSmall.copyWith(
                                          color: sale.isCredit ? AppColors.warningDark : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip(
    WidgetRef ref,
    String label,
    SalesDateFilter filter,
    SalesDateFilter currentFilter,
  ) {
    final isSelected = filter == currentFilter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceVariant,
      labelStyle: AppTypography.labelSmall.copyWith(
        color: isSelected ? Colors.white : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
      onSelected: (_) {
        ref.read(salesControllerProvider.notifier).setDateFilter(filter);
      },
    );
  }
}
