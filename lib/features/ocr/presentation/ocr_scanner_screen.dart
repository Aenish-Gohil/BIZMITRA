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
import '../../../core/widgets/feedback_views.dart';
import '../models/ocr_model.dart';
import '../services/ocr_service.dart';

class OCRScannerScreen extends ConsumerStatefulWidget {
  const OCRScannerScreen({super.key});

  @override
  ConsumerState<OCRScannerScreen> createState() => _OCRScannerScreenState();
}

class _OCRScannerScreenState extends ConsumerState<OCRScannerScreen> {
  @override
  void initState() {
    super.initState();
    // Auto trigger initial scan demo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ocrControllerProvider.notifier).scanBill();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ocrState = ref.watch(ocrControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('OCR Bill Scanner', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            tooltip: 'Rescan Bill',
            onPressed: () => ref.read(ocrControllerProvider.notifier).scanBill(),
          ),
        ],
      ),
      body: ocrState.status == OCRStatus.scanning
          ? const LoadingView(message: 'Scanning & extracting bill items via AI OCR...')
          : ocrState.status == OCRStatus.completed
              ? _buildCompletedView(context)
              : ocrState.result == null
                  ? EmptyState(
                      title: 'Scan Purchase Invoice',
                      description: 'Take a photo of your supplier bill to automatically extract items and update inventory stock.',
                      icon: Icons.document_scanner_rounded,
                      actionText: 'Scan Sample Bill',
                      onAction: () => ref.read(ocrControllerProvider.notifier).scanBill(),
                    )
                  : _buildReviewView(context, ocrState.result!),
    );
  }

  Widget _buildReviewView(BuildContext context, OCRBillResult result) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // OCR Success Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.successDark, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Bill scanned successfully! Review extracted items below before updating stock.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.successDark, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Supplier & Invoice Header
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.supplierName, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  'Invoice #${result.invoiceNumber} • ${DateFormatter.formatShortDate(result.date)}',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Extracted Line Items
          Text(
            'Extracted Items (${result.items.length})',
            style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),

          ...result.items.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: AppCard(
                padding: const EdgeInsets.all(12),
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
                          Text(item.productName, style: AppTypography.labelLarge),
                          Text(
                            'Qty: ${item.quantity} ${item.unit} @ ${CurrencyFormatter.format(item.unitPrice)}/${item.unit}',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(item.total),
                      style: AppTypography.statNumberSmall.copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 14),

          // Bill Total Breakdown Card
          AppCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Items Subtotal', style: AppTypography.bodyMedium),
                    Text(CurrencyFormatter.format(result.subtotal), style: AppTypography.labelLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('GST / Taxes (5%)', style: AppTypography.bodyMedium),
                    Text(CurrencyFormatter.format(result.taxAmount), style: AppTypography.bodyMedium),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Invoice Grand Total', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      CurrencyFormatter.format(result.grandTotal),
                      style: AppTypography.statNumberSmall.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Approve & Commit Button
          AppButton(
            text: 'Confirm & Update Stock 📦',
            onPressed: () async {
              final ok = await ref.read(ocrControllerProvider.notifier).commitBillToInventory();
              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.successDark,
                    content: Text('Inventory stock automatically updated from bill! 🎉'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCompletedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.successSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.successDark, size: 56),
            ),
            const SizedBox(height: 20),
            Text(
              'Stock Successfully Updated!',
              style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'All items from the supplier invoice have been added to your inventory.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'View Inventory',
                    onPressed: () => context.push('/inventory'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Scan Another',
                    variant: AppButtonVariant.outline,
                    onPressed: () => ref.read(ocrControllerProvider.notifier).scanBill(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
