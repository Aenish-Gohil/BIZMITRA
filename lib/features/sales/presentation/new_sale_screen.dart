import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../customers/controllers/customer_controller.dart';
import '../../customers/models/customer_model.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../../inventory/models/product_model.dart';
import '../controllers/sales_controller.dart';
import '../models/sale_model.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  final List<SaleItem> _selectedItems = [];
  Customer? _selectedCustomer;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  final TextEditingController _discountController = TextEditingController(text: '0');
  final TextEditingController _notesController = TextEditingController();

  double get _subtotal => _selectedItems.fold(0.0, (sum, i) => sum + i.subtotal);
  double get _discount => double.tryParse(_discountController.text.trim()) ?? 0.0;
  double get _total => (_subtotal - _discount).clamp(0.0, double.infinity);

  @override
  void initState() {
    super.initState();
    // Default initial item for fast demo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final inventory = ref.read(inventoryControllerProvider);
      if (inventory.products.isNotEmpty) {
        final p = inventory.products.first;
        setState(() {
          _selectedItems.add(
            SaleItem(
              productId: p.id,
              productName: p.name,
              unitPrice: p.sellingPrice,
              quantity: 1,
              unit: p.unit,
            ),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showAddProductModal() {
    final inventory = ref.read(inventoryControllerProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = inventory.products.where((p) {
              return p.name.toLowerCase().contains(query.toLowerCase()) ||
                  p.category.toLowerCase().contains(query.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Select Products', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  TextField(
                    onChanged: (val) => setModalState(() => query = val),
                    decoration: InputDecoration(
                      hintText: 'Search products in stock...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.radiusMd,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final product = filtered[idx];
                        final isAlreadyAdded = _selectedItems.any((i) => i.productId == product.id);

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          title: Text(product.name, style: AppTypography.labelLarge),
                          subtitle: Text(
                            'Stock: ${product.currentStock} ${product.unit} • ${product.category}',
                            style: AppTypography.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                CurrencyFormatter.format(product.sellingPrice),
                                style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                icon: Icon(isAlreadyAdded ? Icons.check_rounded : Icons.add_rounded),
                                onPressed: () {
                                  setState(() {
                                    if (isAlreadyAdded) {
                                      final itemIdx = _selectedItems.indexWhere((i) => i.productId == product.id);
                                      _selectedItems[itemIdx] = _selectedItems[itemIdx].copyWith(
                                        quantity: _selectedItems[itemIdx].quantity + 1,
                                      );
                                    } else {
                                      _selectedItems.add(
                                        SaleItem(
                                          productId: product.id,
                                          productName: product.name,
                                          unitPrice: product.sellingPrice,
                                          quantity: 1,
                                          unit: product.unit,
                                        ),
                                      );
                                    }
                                  });
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSelectCustomerModal() {
    final customers = ref.read(customerControllerProvider).customers;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Select Customer / Khata', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline_rounded)),
                title: const Text('Walk-in Customer (No Khata)'),
                onTap: () {
                  setState(() => _selectedCustomer = null);
                  Navigator.of(context).pop();
                },
              ),
              const Divider(),
              ...customers.map((c) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    child: Text(c.name[0], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                  title: Text(c.name, style: AppTypography.labelLarge),
                  subtitle: Text(
                    'Dues: ${CurrencyFormatter.format(c.outstandingBalance)} • ${c.phone}',
                    style: AppTypography.bodySmall.copyWith(
                      color: c.hasOutstandingDues ? AppColors.warningDark : AppColors.textSecondary,
                    ),
                  ),
                  onTap: () {
                    setState(() => _selectedCustomer = c);
                    Navigator.of(context).pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSaveSale() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one product')),
      );
      return;
    }

    final sale = Sale(
      id: '',
      invoiceNumber: '',
      date: DateTime.now(),
      items: _selectedItems,
      subtotal: _subtotal,
      discount: _discount,
      total: _total,
      paymentMethod: _paymentMethod,
      customerId: _selectedCustomer?.id,
      customerName: _selectedCustomer?.name ?? 'Walk-in Customer',
      customerPhone: _selectedCustomer?.phone,
      notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
    );

    final result = await ref.read(salesControllerProvider.notifier).recordSale(sale);
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDark,
          content: Text('Sale #${result.invoiceNumber} recorded! Total: ${CurrencyFormatter.format(result.total)}'),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('New Sale / Bill', style: AppTypography.titleLarge),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Amount', style: AppTypography.bodySmall),
                    Text(
                      CurrencyFormatter.format(_total),
                      style: AppTypography.statNumberMedium.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AppButton(
                  text: 'Complete Sale',
                  onPressed: _handleSaveSale,
                  leadingIcon: Icons.check_circle_outline_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Selection Card
            AppCard(
              onTap: _showSelectCustomerModal,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: AppRadius.radiusMd,
                    ),
                    child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Customer Account', style: AppTypography.bodySmall),
                        Text(
                          _selectedCustomer?.name ?? 'Walk-in Customer (Cash/UPI)',
                          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (_selectedCustomer != null)
                          Text(
                            'Current Dues: ${CurrencyFormatter.format(_selectedCustomer!.outstandingBalance)}',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.warningDark),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Products Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cart Items (${_selectedItems.length})',
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Item'),
                  onPressed: _showAddProductModal,
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Items List
            if (_selectedItems.isEmpty) ...[
              AppCard(
                onTap: _showAddProductModal,
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.add_shopping_cart_rounded, size: 36, color: AppColors.textMuted),
                      const SizedBox(height: 8),
                      Text('No items in cart', style: AppTypography.bodyMedium),
                      const SizedBox(height: 4),
                      Text('Tap to add products from inventory', style: AppTypography.labelSmall.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ...List.generate(_selectedItems.length, (index) {
                final item = _selectedItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.productName, style: AppTypography.labelLarge),
                              Text(
                                '${CurrencyFormatter.format(item.unitPrice)} / ${item.unit}',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        // Quantity controls
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: AppRadius.radiusSm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 16),
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  setState(() {
                                    if (item.quantity > 1) {
                                      _selectedItems[index] = item.copyWith(quantity: item.quantity - 1);
                                    } else {
                                      _selectedItems.removeAt(index);
                                    }
                                  });
                                },
                              ),
                              Text(
                                '${item.quantity}',
                                style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 16),
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  setState(() {
                                    _selectedItems[index] = item.copyWith(quantity: item.quantity + 1);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        SizedBox(
                          width: 70,
                          child: Text(
                            CurrencyFormatter.format(item.subtotal),
                            style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 18),

            // Payment Mode Selector
            Text('Payment Method', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildPaymentOption(PaymentMethod.cash, Icons.payments_outlined),
                const SizedBox(width: 8),
                _buildPaymentOption(PaymentMethod.upi, Icons.qr_code_rounded),
                const SizedBox(width: 8),
                _buildPaymentOption(PaymentMethod.credit, Icons.account_balance_wallet_outlined),
              ],
            ),
            const SizedBox(height: 18),

            // Bill Calculation Summary
            AppCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal', style: AppTypography.bodyMedium),
                      Text(CurrencyFormatter.format(_subtotal), style: AppTypography.labelLarge),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Discount (₹)', style: AppTypography.bodyMedium),
                      SizedBox(
                        width: 90,
                        height: 38,
                        child: TextField(
                          controller: _discountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          style: AppTypography.labelLarge,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            filled: true,
                            fillColor: AppColors.surfaceVariant,
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.radiusSm,
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Net Total', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                      Text(
                        CurrencyFormatter.format(_total),
                        style: AppTypography.statNumberSmall.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Notes / Remarks
            AppTextField(
              label: 'Optional Note / Reference',
              hintText: 'e.g. Delivered by Chhotu',
              controller: _notesController,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(PaymentMethod method, IconData icon) {
    final isSelected = _paymentMethod == method;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _paymentMethod = method;
            if (method == PaymentMethod.credit && _selectedCustomer == null) {
              _showSelectCustomerModal();
            }
          });
        },
        borderRadius: AppRadius.radiusMd,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primarySoft : AppColors.surface,
            borderRadius: AppRadius.radiusMd,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary, size: 20),
              const SizedBox(height: 4),
              Text(
                method.displayName,
                style: AppTypography.labelSmall.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
