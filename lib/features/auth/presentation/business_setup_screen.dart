import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/auth_controller.dart';

class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  ConsumerState<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController(text: 'Shree Ganesh General Store');
  final _addressController = TextEditingController(text: 'Station Road, Anand, Gujarat');
  final _gstController = TextEditingController();
  String _selectedCategory = AppConstants.businessCategories.first;

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  Future<void> _handleSetup() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).setupBusiness(
      businessName: _businessNameController.text.trim(),
      category: _selectedCategory,
      address: _addressController.text.trim(),
      gstNumber: _gstController.text.trim().isNotEmpty ? _gstController.text.trim() : null,
    );

    if (success && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Setup Business Profile', style: AppTypography.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tell us about your store 🏪',
                  style: AppTypography.displaySmall.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'This customizes your billing, voice commands, and AI insights',
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),

                AppTextField(
                  label: 'Store / Business Name',
                  hintText: 'e.g. Shree Ganesh Kirana Store',
                  controller: _businessNameController,
                  prefixIcon: Icons.store_rounded,
                  validator: (v) => Validators.validateRequired(v, 'Business name'),
                ),
                const SizedBox(height: 20),

                Text(
                  'Business Category',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.radiusMd,
                    border: Border.all(color: AppColors.border, width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                      items: AppConstants.businessCategories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat, style: AppTypography.bodyLarge),
                        );
                      }).toList(),
                      onChanged: (cat) {
                        if (cat != null) setState(() => _selectedCategory = cat);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                AppTextField(
                  label: 'Store Address / Location',
                  hintText: 'e.g. Shop 4, Main Market, Anand',
                  controller: _addressController,
                  prefixIcon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),

                AppTextField(
                  label: 'GST Number (Optional)',
                  hintText: '24AAAAA0000A1Z5',
                  controller: _gstController,
                  prefixIcon: Icons.badge_outlined,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 32),

                AppButton(
                  text: 'Launch BizMitra 🚀',
                  isLoading: authState.status == AuthStatus.loading,
                  onPressed: _handleSetup,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
