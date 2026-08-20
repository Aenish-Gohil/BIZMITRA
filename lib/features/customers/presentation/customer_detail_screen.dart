import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/customer_controller.dart';
import '../models/customer_model.dart';

class CustomerDetailScreen extends ConsumerStatefulWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  ConsumerState<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  void _showRecordPaymentDialog(Customer customer) {
    final amountController = TextEditingController(
      text: customer.outstandingBalance > 0 ? customer.outstandingBalance.toInt().toString() : '',
    );
    final noteController = TextEditingController();
    String paymentMode = 'Cash';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
              title: Text('Record Payment (Jama Karo)', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer: ${customer.name}',
                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Current Dues: ${CurrencyFormatter.format(customer.outstandingBalance)}',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.warningDark),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Payment Amount (₹)',
                      hintText: 'Enter amount received',
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefix: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                        child: Text('₹', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Payment Mode', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['Cash', 'UPI / GPay', 'Bank'].map((mode) {
                        final isSel = paymentMode == mode;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(mode),
                            selected: isSel,
                            selectedColor: AppColors.primarySoft,
                            labelStyle: TextStyle(
                              color: isSel ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) => setDialogState(() => paymentMode = mode),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Note / Reference',
                      hintText: 'e.g. Paid in full',
                      controller: noteController,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.successDark),
                  onPressed: () async {
                    final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                    if (amt > 0) {
                      await ref.read(customerControllerProvider.notifier).recordPayment(
                        customerId: customer.id,
                        amount: amt,
                        paymentMode: paymentMode,
                        note: noteController.text.trim(),
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.successDark,
                            content: Text('Payment of ${CurrencyFormatter.format(amt)} recorded!'),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Save Payment'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerState = ref.watch(customerControllerProvider);
    final customerIndex = customerState.customers.indexWhere((c) => c.id == widget.customerId);

    if (customerIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer Details')),
        body: const Center(child: Text('Customer not found')),
      );
    }

    final customer = customerState.customers[customerIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(customer.name, style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_outlined, color: AppColors.successDark),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling ${customer.name} at ${customer.phone}... 📞')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('WhatsApp reminder sent to ${customer.phone}! 📱')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Outstanding Dues Balance Card
            AppCard(
              gradient: LinearGradient(
                colors: customer.hasOutstandingDues
                    ? [const Color(0xFF78350F), const Color(0xFFB45309)]
                    : [const Color(0xFF064E3B), const Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        customer.hasOutstandingDues ? 'Pending Udhaar / Dues' : 'Balance Settled 🎉',
                        style: AppTypography.labelMedium.copyWith(color: Colors.white70),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: Text(
                          customer.hasOutstandingDues ? 'Payment Due' : 'All Clear',
                          style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(customer.outstandingBalance),
                    style: AppTypography.statNumberLarge.copyWith(color: Colors.white, fontSize: 32),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Receive Payment (Jama)',
                          height: 42,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _showRecordPaymentDialog(customer),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          text: '+ Give Credit (Udhaar)',
                          height: 42,
                          variant: AppButtonVariant.outline,
                          onPressed: () => context.push('/new-sale'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Customer Summary Strip
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text('Total Purchases', style: AppTypography.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(customer.totalPurchases),
                        style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Container(height: 30, width: 1, color: AppColors.border),
                  Column(
                    children: [
                      Text('Total Paid', style: AppTypography.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(customer.totalPaid),
                        style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.successDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ledger Transaction History
            Text(
              'Khata Ledger Transactions (${customer.transactions.length})',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),

            if (customer.transactions.isEmpty) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No transactions recorded yet.'),
                ),
              ),
            ] else ...[
              ...customer.transactions.map((tx) {
                final isCredit = tx.isCreditSale;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCredit ? AppColors.warningSoft : AppColors.successSoft,
                            borderRadius: AppRadius.radiusMd,
                          ),
                          child: Icon(
                            isCredit ? Icons.arrow_outward_rounded : Icons.call_received_rounded,
                            color: isCredit ? AppColors.warningDark : AppColors.successDark,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.description,
                                style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                DateFormatter.formatDisplayDate(tx.date),
                                style: AppTypography.bodySmall.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${isCredit ? "+ " : "- "}${CurrencyFormatter.format(tx.amount)}',
                          style: AppTypography.statNumberSmall.copyWith(
                            color: isCredit ? AppColors.warningDark : AppColors.successDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
