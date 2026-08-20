import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/customer_controller.dart';
import '../models/customer_model.dart';

class AddCustomerDialog extends ConsumerStatefulWidget {
  const AddCustomerDialog({super.key});

  static Future<Customer?> show(BuildContext context) {
    return showDialog<Customer>(
      context: context,
      builder: (context) => const AddCustomerDialog(),
    );
  }

  @override
  ConsumerState<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends ConsumerState<AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _initialBalanceController = TextEditingController(text: '0');

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final initialBalance = double.tryParse(_initialBalanceController.text.trim()) ?? 0.0;

    final customer = Customer(
      id: '',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
      totalPurchases: initialBalance,
      totalPaid: 0.0,
      outstandingBalance: initialBalance,
      transactions: initialBalance > 0
          ? [
              CustomerTransaction(
                id: 'ctx_${DateTime.now().millisecondsSinceEpoch}',
                customerId: '',
                date: DateTime.now(),
                amount: initialBalance,
                type: 'credit_sale',
                description: 'Opening Balance (Old Udhaar)',
              ),
            ]
          : [],
    );

    final created = await ref.read(customerControllerProvider.notifier).addCustomer(customer);
    if (created != null && mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      title: Text('Add New Customer (Khata)', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                label: 'Customer Name',
                hintText: 'e.g. Ramesh Patel',
                controller: _nameController,
                prefixIcon: Icons.person_outline_rounded,
                validator: (v) => Validators.validateRequired(v, 'Customer name'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Mobile Number',
                hintText: '98765 43210',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                prefix: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                  child: Text('+91', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                validator: Validators.validatePhone,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Address / Area (Optional)',
                hintText: 'e.g. Near Bus Stand, Anand',
                controller: _addressController,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Opening Udhaar / Due Balance (₹)',
                hintText: '0',
                controller: _initialBalanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefix: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                  child: Text('₹', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          child: const Text('Save Customer'),
        ),
      ],
    );
  }
}
