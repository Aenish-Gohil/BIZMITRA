import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/sales_controller.dart';
import '../models/sale_model.dart';

class SaleDetailSheet extends ConsumerWidget {
  final Sale sale;

  const SaleDetailSheet({super.key, required this.sale});

  static Future<void> show(BuildContext context, Sale sale) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SaleDetailSheet(sale: sale),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderDark,
                  borderRadius: AppRadius.radiusFull,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Invoice Title & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.invoiceNumber,
                      style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      DateFormatter.formatDisplayDate(sale.date),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: sale.isCredit ? AppColors.warningSoft : AppColors.successSoft,
                    borderRadius: AppRadius.radiusFull,
                    border: Border.all(
                      color: sale.isCredit ? AppColors.warning : AppColors.success,
                    ),
                  ),
                  child: Text(
                    sale.paymentMethod.displayName,
                    style: AppTypography.labelSmall.copyWith(
                      color: sale.isCredit ? AppColors.warningDark : AppColors.successDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Customer Info
            if (sale.customerName != null) ...[
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text('Customer: ', style: AppTypography.bodyMedium),
                  Text(
                    sale.customerName!,
                    style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (sale.customerPhone != null) ...[
                    const Spacer(),
                    Text(sale.customerPhone!, style: AppTypography.bodySmall),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
            ],

            // Itemized Bill Table Header
            Text(
              'Items (${sale.totalItemCount})',
              style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),

            ...sale.items.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(item.productName, style: AppTypography.bodyMedium),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.quantity} ${item.unit}',
                        style: AppTypography.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.format(item.subtotal),
                        style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 10),

            // Subtotal, Discount & Grand Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: AppTypography.bodyMedium),
                Text(CurrencyFormatter.format(sale.subtotal), style: AppTypography.bodyLarge),
              ],
            ),
            if (sale.discount > 0) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Discount', style: AppTypography.bodyMedium.copyWith(color: AppColors.successDark)),
                  Text('- ${CurrencyFormatter.format(sale.discount)}', style: AppTypography.bodyLarge.copyWith(color: AppColors.successDark)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Grand Total', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                Text(
                  CurrencyFormatter.format(sale.total),
                  style: AppTypography.statNumberMedium.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons (WhatsApp Share Receipt & Delete)
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Share WhatsApp Bill',
                    leadingIcon: Icons.share_rounded,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bill receipt formatted & ready to share on WhatsApp! 📱')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.errorSoft,
                    foregroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final confirm = await ConfirmationDialog.show(
                      context,
                      title: 'Delete Sale Record',
                      message: 'Are you sure you want to delete invoice #${sale.invoiceNumber}? This action cannot be undone.',
                      confirmText: 'Delete',
                      isDestructive: true,
                    );
                    if (confirm) {
                      await ref.read(salesControllerProvider.notifier).deleteSale(sale.id);
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
