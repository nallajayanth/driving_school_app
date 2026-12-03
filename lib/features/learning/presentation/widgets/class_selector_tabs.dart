import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/l10n_extension.dart';
import '../../domain/driving_class.dart';

/// Compact class selection pills (e.g. GW / Class B) designed to keep
/// questions immediately visible above the fold.
class ClassSelectorTabs extends StatelessWidget {
  const ClassSelectorTabs({
    super.key,
    required this.classes,
    required this.selectedClassCode,
    required this.onClassSelected,
  });

  final List<DrivingClass> classes;
  final String selectedClassCode;
  final ValueChanged<String> onClassSelected;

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

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx < classes.length - 1 ? 8 : 0,
            ),
            child: Tooltip(
              message: isGw ? l10n.learningClassGwDesc : l10n.learningClassBDesc,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onClassSelected(drivingClass.code),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primarySubtle
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? const [
                              BoxShadow(
                                color: Color.fromRGBO(37, 99, 235, 0.08),
                                blurRadius: 6,
                                offset: Offset(0, 2),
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
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.learningClassLabel(drivingClass.code),
                            style: AppTextStyles.label.copyWith(
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              codeUpper,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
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
        );
      }).toList(),
    );
  }
}
