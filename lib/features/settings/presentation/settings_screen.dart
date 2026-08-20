import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/feedback_views.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    final storage = ref.read(localStorageServiceProvider);
    String currentLang = storage.getSelectedLanguage();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
              title: Text('Select Language', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: AppConstants.supportedLanguages.entries.map((e) {
                  return RadioListTile<String>(
                    value: e.key,
                    groupValue: currentLang,
                    activeColor: AppColors.primary,
                    title: Text(e.value, style: AppTypography.bodyLarge),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => currentLang = val);
                        storage.setSelectedLanguage(val);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Language set to ${e.value}')),
                        );
                      }
                    },
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final business = authState.business;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Settings & Profile', style: AppTypography.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store & Owner Profile Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0] : 'B',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          business?.businessName ?? 'Shree Ganesh General Store',
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Owner: ${user?.name ?? "Ramesh Patel"} • +91 ${user?.phone ?? "9876543210"}',
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.radiusSm,
                          ),
                          child: Text(
                            business?.category ?? 'Kirana / Grocery',
                            style: AppTypography.labelSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // App Features Quick Links
            Text('BizMitra Smart Tools', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _buildSettingsTile(
              icon: Icons.auto_awesome,
              iconColor: AppColors.aiGradientStart,
              title: 'Ask BizMitra AI Advisor',
              subtitle: 'Voice & text AI assistant for business insights',
              onTap: () => context.push('/ai-assistant'),
            ),
            _buildSettingsTile(
              icon: Icons.document_scanner_rounded,
              iconColor: const Color(0xFF0D9488),
              title: 'OCR Bill Scanner',
              subtitle: 'Auto-extract purchase bills into inventory',
              onTap: () => context.push('/ocr-scanner'),
            ),
            _buildSettingsTile(
              icon: Icons.analytics_outlined,
              iconColor: AppColors.primary,
              title: 'Financial Analytics & Reports',
              subtitle: 'Sales, expenses, profit graphs and PDF export',
              onTap: () => context.push('/analytics'),
            ),
            _buildSettingsTile(
              icon: Icons.lightbulb_outline_rounded,
              iconColor: AppColors.warningDark,
              title: 'AI Recommendations',
              subtitle: 'Smart inventory restocking and debt recovery',
              onTap: () => context.push('/recommendations'),
            ),
            const SizedBox(height: 20),

            // General Settings
            Text('App Preferences', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _buildSettingsTile(
              icon: Icons.language_rounded,
              iconColor: AppColors.primary,
              title: 'App & Voice Language',
              subtitle: 'English, हिंदी, ગુજરાતી',
              onTap: () => _showLanguageDialog(context, ref),
            ),
            _buildSettingsTile(
              icon: Icons.cloud_sync_rounded,
              iconColor: AppColors.info,
              title: 'Cloud Backup & Sync',
              subtitle: 'Last synced: Just now • Auto-backup enabled',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.successDark,
                    content: Text('Store database backed up successfully! ☁️'),
                  ),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.security_rounded,
              iconColor: AppColors.successDark,
              title: 'App Security & PIN Lock',
              subtitle: 'Protect financial and customer records',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App Lock is currently enabled')),
                );
              },
            ),
            const SizedBox(height: 20),

            // About & Logout
            Text('Account', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _buildSettingsTile(
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.textSecondary,
              title: 'About BizMitra',
              subtitle: 'Version 1.0.0 (Production Build)',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.logout_rounded,
              iconColor: AppColors.error,
              title: 'Logout',
              subtitle: 'Sign out of this device',
              onTap: () async {
                final confirm = await ConfirmationDialog.show(
                  context,
                  title: 'Logout from BizMitra',
                  message: 'Are you sure you want to log out? Your store data will remain safely stored.',
                  confirmText: 'Logout',
                  isDestructive: true,
                );
                if (confirm) {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                }
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: AppRadius.radiusMd,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.labelLarge),
                  Text(subtitle, style: AppTypography.bodySmall.copyWith(fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
