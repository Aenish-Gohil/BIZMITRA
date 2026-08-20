import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/inventory_controller.dart';
import '../models/product_model.dart';
import 'add_edit_product_screen.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  void _showQuickStockAdjustDialog(BuildContext context, WidgetRef ref, Product product) {
    final qtyController = TextEditingController(text: '5');
    bool isAdding = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
              title: Text('Adjust Stock: ${product.name}', style: AppTypography.titleSmall),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Current Stock: ${product.currentStock} ${product.unit}',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('+ Add Stock'),
                          selected: isAdding,
                          selectedColor: AppColors.successSoft,
                          labelStyle: TextStyle(
                            color: isAdding ? AppColors.successDark : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setDialogState(() => isAdding = true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('- Reduce Stock'),
                          selected: !isAdding,
                          selectedColor: AppColors.errorSoft,
                          labelStyle: TextStyle(
                            color: !isAdding ? AppColors.errorDark : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setDialogState(() => isAdding = false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: AppTypography.displaySmall,
                    decoration: InputDecoration(
                      hintText: 'Quantity',
                      suffixText: product.unit,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final qty = int.tryParse(qtyController.text.trim()) ?? 0;
                    if (qty > 0) {
                      final delta = isAdding ? qty : -qty;
                      await ref.read(inventoryControllerProvider.notifier).adjustStock(product.id, delta);
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryState = ref.watch(inventoryControllerProvider);
    final products = inventoryState.filteredProducts;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Stock & Inventory', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: 'Barcode Scanner',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Barcode scanner active! Point camera at product barcode 📸')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.document_scanner_rounded),
            tooltip: 'OCR Invoice Scanner',
            onPressed: () => context.push('/ocr-scanner'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
          );
        },
      ),
      body: Column(
        children: [
          // Search & Filter Strip
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: AppColors.surface,
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => ref.read(inventoryControllerProvider.notifier).setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search product by name, barcode, or SKU...',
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

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: inventoryState.availableCategories.map((cat) {
                      final isSelected = inventoryState.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surfaceVariant,
                          labelStyle: AppTypography.labelSmall.copyWith(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
                          onSelected: (_) {
                            ref.read(inventoryControllerProvider.notifier).setCategory(cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Stock Metrics Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.surfaceVariant,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${inventoryState.totalProductsCount} Products',
                  style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    if (inventoryState.lowStockCount > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warningSoft,
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: Text(
                          '${inventoryState.lowStockCount} Low Stock',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.warningDark, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (inventoryState.outOfStockCount > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.errorSoft,
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: Text(
                          '${inventoryState.outOfStockCount} Out of Stock',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.errorDark, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Products List
          Expanded(
            child: inventoryState.isLoading
                ? const LoadingView(message: 'Loading inventory...')
                : products.isEmpty
                    ? EmptyState(
                        title: 'No products found',
                        description: 'Add products or scan purchase invoices to populate your store inventory.',
                        icon: Icons.inventory_2_outlined,
                        actionText: 'Add Product',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.name,
                                              style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${product.category} • SKU: ${product.sku ?? "N/A"}',
                                              style: AppTypography.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      _buildStockBadge(product),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(),
                                  const SizedBox(height: 8),

                                  // Pricing & Quick Adjust
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Selling Price', style: AppTypography.bodySmall),
                                          Text(
                                            CurrencyFormatter.format(product.sellingPrice),
                                            style: AppTypography.statNumberSmall.copyWith(color: AppColors.primary),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Profit/Unit', style: AppTypography.bodySmall),
                                          Text(
                                            '+${CurrencyFormatter.format(product.profitMargin)}',
                                            style: AppTypography.labelLarge.copyWith(color: AppColors.successDark, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          IconButton.filledTonal(
                                            icon: const Icon(Icons.edit_outlined, size: 18),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) => AddEditProductScreen(productToEdit: product),
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton.filledTonal(
                                            icon: const Icon(Icons.tune_rounded, size: 18),
                                            tooltip: 'Adjust Stock',
                                            onPressed: () => _showQuickStockAdjustDialog(context, ref, product),
                                          ),
                                        ],
                                      ),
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

  Widget _buildStockBadge(Product product) {
    Color bg;
    Color fg;
    String label;

    switch (product.stockStatus) {
      case StockStatus.healthy:
        bg = AppColors.successSoft;
        fg = AppColors.successDark;
        label = '${product.currentStock} in stock';
        break;
      case StockStatus.low:
        bg = AppColors.warningSoft;
        fg = AppColors.warningDark;
        label = 'Low: ${product.currentStock} ${product.unit}';
        break;
      case StockStatus.outOfStock:
        bg = AppColors.errorSoft;
        fg = AppColors.errorDark;
        label = 'Out of stock';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.radiusFull,
        border: Border.all(color: fg.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
