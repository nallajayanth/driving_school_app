import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/l10n_extension.dart';

/// Displays a question diagram or traffic photograph loaded from HTTPS storage
/// without cropping, with adaptive loading progress and an error fallback.
class QuestionMediaImage extends StatelessWidget {
  const QuestionMediaImage({
    super.key,
    required this.mediaUrl,
    this.maxHeight = 220,
    this.showBorder = false,
  });

  final String mediaUrl;
  final double maxHeight;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: showBorder ? Border.all(color: AppColors.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        mediaUrl,
        fit: BoxFit.contain,
        width: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: 160,
            color: AppColors.surfaceVariant,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          height: 120,
          color: AppColors.surfaceVariant,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 28,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.questionImageUnavailable,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
