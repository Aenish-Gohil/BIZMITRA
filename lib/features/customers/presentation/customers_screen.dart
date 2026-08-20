import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/customer_controller.dart';
import 'add_customer_dialog.dart';
import 'customer_detail_screen.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerState = ref.watch(customerControllerProvider);
    final customers = customerState.filteredCustomers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Customer Khata (Udhaar)', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Send All Dues Summary',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Khata summary generated! 📊')),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Customer', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => AddCustomerDialog.show(context),
      ),
      body: Column(
        children: [
          // Total Dues Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF78350F), Color(0xFFB45309)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pending Udhaar (Dues)',
                      style: AppTypography.labelSmall.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(customerState.totalOutstandingDues),
                      style: AppTypography.statNumberLarge.copyWith(color: Colors.white),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: AppRadius.radiusFull,
                  ),
                  child: Text(
                    '${customerState.customersWithDuesCount} Pending',
                    style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Search & Filter Strip
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => ref.read(customerControllerProvider.notifier).setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Search customer name or phone...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.radiusFull,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Only Dues'),
                  selected: customerState.onlyWithDues,
                  selectedColor: AppColors.warningSoft,
                  labelStyle: TextStyle(
                    color: customerState.onlyWithDues ? AppColors.warningDark : AppColors.textSecondary,
                    fontWeight: customerState.onlyWithDues ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  onSelected: (val) {
                    ref.read(customerControllerProvider.notifier).toggleOnlyWithDues(val);
                  },
                ),
              ],
            ),
          ),

          // Customers List
          Expanded(
            child: customerState.isLoading
                ? const LoadingView(message: 'Loading customer accounts...')
                : customers.isEmpty
                    ? EmptyState(
                        title: 'No customers found',
                        description: 'Add customers to track their credit sales and record payments.',
                        icon: Icons.people_outline_rounded,
                        actionText: 'Add Customer',
                        onAction: () => AddCustomerDialog.show(context),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final customer = customers[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CustomerDetailScreen(customerId: customer.id),
                                  ),
                                );
                              },
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: customer.hasOutstandingDues
                                        ? AppColors.warningSoft
                                        : AppColors.primarySoft,
                                    child: Text(
                                      customer.name[0],
                                      style: TextStyle(
                                        color: customer.hasOutstandingDues
                                            ? AppColors.warningDark
                                            : AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          customer.name,
                                          style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '📱 +91 ${customer.phone}',
                                          style: AppTypography.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(customer.outstandingBalance),
                                        style: AppTypography.statNumberSmall.copyWith(
                                          color: customer.hasOutstandingDues
                                              ? AppColors.warningDark
                                              : AppColors.successDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        customer.hasOutstandingDues ? 'Pending Dues' : 'Settled',
                                        style: AppTypography.labelSmall.copyWith(
                                          color: customer.hasOutstandingDues
                                              ? AppColors.warningDark
                                              : AppColors.successDark,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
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
}
