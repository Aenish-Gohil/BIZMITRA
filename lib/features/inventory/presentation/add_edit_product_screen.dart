import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/inventory_controller.dart';
import '../models/product_model.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final Product? productToEdit;

  const AddEditProductScreen({super.key, this.productToEdit});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  String _selectedCategory = 'Biscuits & Snacks';
  String _selectedUnit = 'pkt';

  final List<String> _categories = [
    'Biscuits & Snacks',
    'Dairy',
    'Edible Oils',
    'Grocery & Spices',
    'Flour & Grains',
    'Instant Food',
    'Home & Cleaning',
    'Beverages',
    'Personal Care',
    'General',
  ];

  final List<String> _units = ['pkt', 'pcs', 'kg', 'g', 'ltr', 'ml', 'box', 'bag'];

  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;
    _nameController = TextEditingController(text: p?.name ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? '');
    _purchasePriceController = TextEditingController(text: p != null ? p.purchasePrice.toString() : '');
    _sellingPriceController = TextEditingController(text: p != null ? p.sellingPrice.toString() : '');
    _stockController = TextEditingController(text: p != null ? p.currentStock.toString() : '10');
    _minStockController = TextEditingController(text: p != null ? p.minStock.toString() : '5');
    if (p != null) {
      _selectedCategory = p.category;
      _selectedUnit = p.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final purchasePrice = double.parse(_purchasePriceController.text.trim());
    final sellingPrice = double.parse(_sellingPriceController.text.trim());
    final stock = int.parse(_stockController.text.trim());
    final minStock = int.parse(_minStockController.text.trim());

    final product = Product(
      id: widget.productToEdit?.id ?? '',
      name: _nameController.text.trim(),
      sku: _skuController.text.trim().isNotEmpty ? _skuController.text.trim() : null,
      barcode: _barcodeController.text.trim().isNotEmpty ? _barcodeController.text.trim() : null,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      currentStock: stock,
      minStock: minStock,
      category: _selectedCategory,
      unit: _selectedUnit,
    );

    bool success;
    if (widget.productToEdit != null) {
      success = await ref.read(inventoryControllerProvider.notifier).updateProduct(product);
    } else {
      success = await ref.read(inventoryControllerProvider.notifier).addProduct(product);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDark,
          content: Text('${product.name} saved successfully!'),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productToEdit != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(isEditing ? 'Edit Product' : 'Add New Product', style: AppTypography.titleLarge),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: AppButton(
            text: isEditing ? 'Update Product' : 'Save to Inventory',
            onPressed: _handleSave,
            leadingIcon: Icons.save_rounded,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Product Name',
                hintText: 'e.g. Parle-G Gold Biscuits (800g)',
                controller: _nameController,
                prefixIcon: Icons.inventory_2_outlined,
                validator: (v) => Validators.validateRequired(v, 'Product name'),
              ),
              const SizedBox(height: 16),

              // Category & Unit Row
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Category', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              items: _categories.map((c) {
                                return DropdownMenuItem(value: c, child: Text(c, style: AppTypography.bodyMedium));
                              }).toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _selectedCategory = v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedUnit,
                              isExpanded: true,
                              items: _units.map((u) {
                                return DropdownMenuItem(value: u, child: Text(u, style: AppTypography.bodyMedium));
                              }).toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _selectedUnit = v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pricing Row
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Purchase Price (₹)',
                      hintText: '65.0',
                      controller: _purchasePriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefix: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        child: Text('₹', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      validator: (v) => Validators.validatePositiveAmount(v, 'Purchase price'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Selling Price (MRP) (₹)',
                      hintText: '80.0',
                      controller: _sellingPriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefix: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        child: Text('₹', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      validator: (v) => Validators.validatePositiveAmount(v, 'Selling price'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stock & Min Threshold Row
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Current Stock',
                      hintText: '10',
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.format_list_numbered_rounded,
                      validator: (v) => Validators.validateNonNegativeInteger(v, 'Current stock'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Low Stock Alert At',
                      hintText: '5',
                      controller: _minStockController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.warning_amber_rounded,
                      validator: (v) => Validators.validateNonNegativeInteger(v, 'Minimum stock'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Barcode / SKU
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Barcode / EAN (Optional)',
                      hintText: '8901719101012',
                      controller: _barcodeController,
                      prefixIcon: Icons.qr_code_scanner_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'SKU Code (Optional)',
                      hintText: 'PG-800',
                      controller: _skuController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
