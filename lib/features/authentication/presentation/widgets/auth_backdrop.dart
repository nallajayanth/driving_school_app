import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Soft top-to-bottom atmospheric backdrop shared across authentication screens.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEEF4FF),
            AppColors.background,
            AppColors.background,
          ],
          stops: [0.0, 0.36, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// Shared clean input decoration builder for authentication forms.
InputDecoration buildAuthInputDecoration({
  required String hintText,
  required IconData prefixIcon,
  Widget? suffixIcon,
}) {
  final radius = BorderRadius.circular(AppConstants.radiusMd);
  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.background.withValues(alpha: 0.75),
    prefixIcon: Icon(
      prefixIcon,
      color: AppColors.textSecondary,
      size: 20,
    ),
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppConstants.spacingMd,
      vertical: 15,
    ),
    border: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.error, width: 1.8),
    ),
  );
}
