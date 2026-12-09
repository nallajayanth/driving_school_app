import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/domain/driving_class.dart';

/// Flagship Exam Simulator Launchpad allowing candidates to select driving classes
/// (GW, Class B, or combined) and enter a timed 30-minute preliminary exam.
class PreliminaryCheckScreen extends ConsumerWidget {
  const PreliminaryCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final eligibleClassesAsync = ref.watch(eligibleExamClassesProvider);
    final selectionState = ref.watch(preliminarySelectionProvider);

    return Scaffold(
      body: SafeArea(
        child: eligibleClassesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingBase),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppConstants.spacingBase),
                  Text(
                    l10n.preCheckUnableLoadClasses,
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppConstants.spacingBase),
                  AppButton(
                    label: l10n.commonRetry,
                    isFullWidth: false,
                    onPressed: () =>
                        ref.invalidate(eligibleExamClassesProvider),
                  ),
                ],
              ),
            ),
          ),
          data: (availableClasses) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spacingBase),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Midnight-Indigo Exam Simulator Hero Card
                  StaggeredEntrance(
                    index: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: AppColors.heroDarkGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -28,
                              top: -28,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF38BDF8).withValues(
                                    alpha: 0.14,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(
                                AppConstants.spacingBase,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    constraints: const BoxConstraints(
                                      maxWidth: 270,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.26,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          child: Image.asset(
                                            'assets/images/app_logo.png',
                                            width: 16,
                                            height: 16,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    const Icon(
                                                      Icons.speed_rounded,
                                                      size: 14,
                                                      color: Color(0xFF38BDF8),
                                                    ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            l10n.preCheckOfficialBadge,
                                            style: AppTextStyles.caption.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.4,
                                              fontSize: 10.5,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n.preCheckTitle,
                                    style: AppTextStyles.h1.copyWith(
                                      fontSize: 22,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    l10n.preCheckSubtitle,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.84,
                                      ),
                                      height: 1.4,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      _buildHeroSpecPill(
                                        Icons.timer_outlined,
                                        '30:00',
                                      ),
                                      _buildHeroSpecPill(
                                        Icons.quiz_outlined,
                                        l10n.learningQuestionsCountBadge(
                                          selectionState.totalQuestions > 0
                                              ? selectionState.totalQuestions
                                              : 40,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),

                  // Class selection heading
                  StaggeredEntrance(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.preCheckAvailableClasses,
                          style: AppTextStyles.h3.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSm),

                        // Class items
                        ...availableClasses.map((dClass) {
                          final isSelected = selectionState.selectedClassCodes
                              .contains(dClass.code);

                          return _buildClassOptionCard(
                            context: context,
                            dClass: dClass,
                            isSelected: isSelected,
                            onTap: () {
                              ref
                                  .read(preliminarySelectionProvider.notifier)
                                  .toggleClass(dClass.code, availableClasses);
                            },
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingMd),

                  // Total questions summary card
                  StaggeredEntrance(
                    index: 2,
                    child: AppCard(
                      backgroundColor: AppColors.surface,
                      borderColor: selectionState.canStart
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: selectionState.canStart
                                      ? AppColors.primaryActionGradient
                                      : null,
                                  color: selectionState.canStart
                                      ? null
                                      : AppColors.primarySubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  Icons.format_list_numbered_rounded,
                                  color: selectionState.canStart
                                      ? Colors.white
                                      : AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.preCheckTotalQuestions(
                                        selectionState.totalQuestions,
                                      ),
                                      style: AppTextStyles.bodyLarge.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      selectionState.selectedClassCodes.isEmpty
                                          ? l10n.preCheckSelectAtLeastOne
                                          : l10n.preCheckSelectedClasses(
                                              selectionState.selectedClassCodes
                                                  .join(', '),
                                            ),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            l10n.preCheckBonusNote,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textMuted,
                              fontStyle: FontStyle.italic,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingLg),

                  // Start Preliminary Check primary button
                  StaggeredEntrance(
                    index: 3,
                    child: AppButton(
                      label: l10n.preCheckTitle,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      onPressed: selectionState.canStart
                          ? () async {
                              final selectedList = selectionState
                                  .selectedClassCodes
                                  .toList();
                              await ref
                                  .read(examSessionProvider.notifier)
                                  .startSession(selectedList);
                              if (context.mounted) {
                                context.go('/exam-session');
                              }
                            }
                          : null,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXl),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroSpecPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: const Color(0xFF7DD3FC)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassOptionCard({
    required BuildContext context,
    required DrivingClass dClass,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final l10n = context.l10n;
    final isGw = dClass.code.toUpperCase() == 'GW';
    final localizedDesc = isGw
        ? l10n.preCheckClassGwDesc
        : (dClass.code.toUpperCase() == 'B'
              ? l10n.preCheckClassBDesc
              : dClass.description);

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      onTap: onTap,
      borderColor: isSelected ? AppColors.primary : AppColors.border,
      backgroundColor: isSelected ? AppColors.primarySubtle : AppColors.surface,
      elevation: isSelected ? 1 : 0,
      child: Row(
        children: [
          // Styled Icon badge with smooth selection color transition
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: isSelected ? AppColors.primaryActionGradient : null,
              color: isSelected ? null : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              isGw ? Icons.psychology_rounded : Icons.directions_car_rounded,
              size: 22,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(width: AppConstants.spacingBase),

          // Title and question count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.preCheckClassItemTitle(
                    dClass.code,
                    dClass.preliminaryExamQuestionsCount,
                  ),
                  style: AppTextStyles.h3.copyWith(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (localizedDesc != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    localizedDesc,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Animated Checkbox indicator
          AnimatedScale(
            scale: isSelected ? 1.08 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: isSelected ? AppColors.primaryActionGradient : null,
                color: isSelected ? null : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 15,
                      color: AppColors.textInverse,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
