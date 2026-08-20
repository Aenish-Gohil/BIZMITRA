import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, outline, danger, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isFullWidth;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.width,
    this.height = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = isFullWidth ? double.infinity : width;

    Widget buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(_getTextColor()),
            ),
          )
        else ...[
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 20, color: _getTextColor()),
            const SizedBox(width: AppSpacing.sm),
          ],
          Text(
            text,
            style: AppTypography.labelLarge.copyWith(
              color: _getTextColor(),
              fontSize: 15,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 20, color: _getTextColor()),
          ],
        ],
      ],
    );

    return SizedBox(
      width: effectiveWidth,
      height: height,
      child: _buildButtonByVariant(buttonContent),
    );
  }

  Widget _buildButtonByVariant(Widget child) {
    switch (variant) {
      case AppButtonVariant.primary:
        return Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.radiusMd,
            gradient: const LinearGradient(
              colors: [AppColors.primaryLight, AppColors.primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: onPressed != null && !isLoading ? AppShadows.primaryButton : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: AppRadius.radiusMd,
              onTap: isLoading ? null : onPressed,
              child: Center(child: child),
            ),
          ),
        );

      case AppButtonVariant.secondary:
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondaryLight,
            foregroundColor: AppColors.secondary,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          ),
          onPressed: isLoading ? null : onPressed,
          child: child,
        );

      case AppButtonVariant.outline:
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.borderDark, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          ),
          onPressed: isLoading ? null : onPressed,
          child: child,
        );

      case AppButtonVariant.danger:
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          ),
          onPressed: isLoading ? null : onPressed,
          child: child,
        );

      case AppButtonVariant.text:
        return TextButton(
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusSm),
          ),
          onPressed: isLoading ? null : onPressed,
          child: child,
        );
    }
  }

  Color _getTextColor() {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return Colors.white;
      case AppButtonVariant.secondary:
        return AppColors.secondary;
      case AppButtonVariant.outline:
        return AppColors.textPrimary;
      case AppButtonVariant.text:
        return AppColors.primary;
    }
  }
}
