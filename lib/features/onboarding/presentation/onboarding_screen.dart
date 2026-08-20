import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

class OnboardingItem {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final String badge;

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.badge,
  });
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedLanguage = AppConstants.langEnglish;

  final List<OnboardingItem> _pages = const [
    OnboardingItem(
      title: 'Just Speak.\nBizMitra Manages All.',
      description: 'Record sales, add inventory, and log daily expenses by simply speaking in Gujarati, Hindi, or English.',
      icon: Icons.mic_rounded,
      iconColor: AppColors.aiGradientStart,
      badge: 'Multilingual Voice AI',
    ),
    OnboardingItem(
      title: 'Khata & Customer\nDues Auto-Managed',
      description: 'Track Udhaar/Credit balances automatically. Send polite WhatsApp reminders and receive UPI payments directly.',
      icon: Icons.account_balance_wallet_rounded,
      iconColor: AppColors.primaryLight,
      badge: 'Zero Loss Khata',
    ),
    OnboardingItem(
      title: 'Smart Stock & OCR\nInstant Bill Scanner',
      description: 'Snap photos of purchase bills to auto-update product stocks. Get AI alerts before items run out of stock.',
      icon: Icons.document_scanner_rounded,
      iconColor: AppColors.success,
      badge: 'Automated OCR Scanner',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            children: [
              // Top Bar with Language Selector & Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Language Selector Dropdown Chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.radiusFull,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedLanguage,
                        isDense: true,
                        icon: const Icon(Icons.language_rounded, size: 16, color: AppColors.primary),
                        items: AppConstants.supportedLanguages.entries.map((e) {
                          return DropdownMenuItem<String>(
                            value: e.key,
                            child: Text(
                              e.value,
                              style: AppTypography.labelSmall.copyWith(color: AppColors.textPrimary),
                            ),
                          );
                        }).toList(),
                        onChanged: (lang) {
                          if (lang != null) {
                            setState(() => _selectedLanguage = lang);
                            ref.read(localStorageServiceProvider).setSelectedLanguage(lang);
                          }
                        },
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Skip',
                      style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),

              // Page View for Slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Floating Hero Illustration Container
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: item.iconColor.withOpacity(0.12),
                            border: Border.all(color: item.iconColor.withOpacity(0.3), width: 2),
                          ),
                          child: Center(
                            child: Icon(item.icon, size: 68, color: item.iconColor),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.radiusFull,
                          ),
                          child: Text(
                            item.badge,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item.title,
                          style: AppTypography.displaySmall.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.description,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Page Indicators & Next Button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppColors.primary : AppColors.borderDark,
                      borderRadius: AppRadius.radiusFull,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),

              AppButton(
                text: _currentPage == _pages.length - 1 ? 'Get Started 🚀' : 'Next',
                onPressed: () {
                  if (_currentPage < _pages.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _completeOnboarding();
                  }
                },
                trailingIcon: _currentPage == _pages.length - 1 ? null : Icons.arrow_forward_rounded,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _completeOnboarding() async {
    await ref.read(localStorageServiceProvider).setOnboardingComplete(true);
    if (!mounted) return;
    context.go('/login');
  }
}
