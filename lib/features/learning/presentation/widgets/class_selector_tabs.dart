import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../../l10n/l10n_extension.dart';
import '../../domain/driving_class.dart';

/// Compact class selection pills (e.g. GW / Class B) with tactile animation.
/// Supports both dark hero glass mode and light card mode.
class ClassSelectorTabs extends StatelessWidget {
  const ClassSelectorTabs({
    super.key,
    required this.classes,
    required this.selectedClassCode,
    required this.onClassSelected,
    this.darkSurface = false,
  });

  final List<DrivingClass> classes;
  final String selectedClassCode;
  final ValueChanged<String> onClassSelected;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (classes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: classes.asMap().entries.map((entry) {
        final idx = entry.key;
        final drivingClass = entry.value;
        final codeUpper = drivingClass.code.toUpperCase();
        final isSelected = codeUpper == selectedClassCode.toUpperCase();
        final isGw = codeUpper == 'GW';

        final Color bgColor;
        final Color borderColor;
        final Color iconColor;
        final Color labelColor;
        final Color badgeBg;
        final Color badgeText;

        if (darkSurface) {
          bgColor = isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.10);
          borderColor = isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.20);
          iconColor = isSelected ? AppColors.primary : const Color(0xFF7DD3FC);
          labelColor = isSelected ? AppColors.primaryDark : Colors.white;
          badgeBg = isSelected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.18);
          badgeText = Colors.white;
        } else {
          bgColor = isSelected ? AppColors.primarySubtle : AppColors.surface;
          borderColor = isSelected ? AppColors.primary : AppColors.border;
          iconColor = isSelected ? AppColors.primary : AppColors.textSecondary;
          labelColor = isSelected ? AppColors.primaryDark : AppColors.textPrimary;
          badgeBg = isSelected ? AppColors.primary : AppColors.surfaceVariant;
          badgeText = isSelected ? Colors.white : AppColors.textSecondary;
        }

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx < classes.length - 1 ? 8 : 0,
            ),
            child: Tooltip(
              message: isGw ? l10n.learningClassGwDesc : l10n.learningClassBDesc,
              child: TactileScaleTap(
                onTap: () => onClassSelected(drivingClass.code),
                pressedScale: 0.97,
                enableHaptics: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onClassSelected(drivingClass.code),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8.5,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected ? 1.4 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: (darkSurface
                                          ? Colors.black
                                          : AppColors.primary)
                                      .withValues(alpha: darkSurface ? 0.18 : 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isGw
                                  ? Icons.menu_book_rounded
                                  : Icons.directions_car_filled_rounded,
                              size: 16,
                              color: iconColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.learningClassLabel(drivingClass.code),
                              style: AppTextStyles.label.copyWith(
                                color: labelColor,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Text(
                                codeUpper,
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: badgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
